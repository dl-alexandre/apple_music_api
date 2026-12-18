defmodule AppleMusicAPI.CatalogTest do
  use ExUnit.Case, async: true

  alias AppleMusicAPI.TestKey

  setup do
    bypass = Bypass.open()

    opts = [
      team_id: "TEAMID1234",
      key_id: "KEYID56789",
      private_key: TestKey.pem(),
      base_url: "http://localhost:#{bypass.port}",
      storefront: "us",
      req_options: [retry: false]
    ]

    %{bypass: bypass, opts: opts}
  end

  test "charts send supported chart, localization, pagination, and modifier options", %{
    bypass: bypass,
    opts: opts
  } do
    Bypass.expect_once(bypass, "GET", "/v1/catalog/gb/charts", fn conn ->
      query = Plug.Conn.fetch_query_params(conn).query_params

      assert query["types"] == "songs,albums"
      assert query["chart"] == "most-played"
      assert query["genre"] == "20"
      assert query["limit"] == "50"
      assert query["offset"] == "25"
      assert query["with"] == "cityCharts"
      assert query["l"] == "en-GB"
      assert [_token] = Plug.Conn.get_req_header(conn, "authorization")

      json(conn, %{"results" => %{"songs" => []}})
    end)

    assert {:ok, %{"results" => _}} =
             AppleMusicAPI.get_charts(
               Keyword.merge(opts,
                 storefront: "gb",
                 types: ["songs", "albums"],
                 chart: "most-played",
                 genre: "20",
                 limit: 50,
                 offset: "25",
                 with: ["cityCharts"],
                 l: "en-GB"
               )
             )
  end

  test "recommendations use the personalized endpoint and Music User Token", %{
    bypass: bypass,
    opts: opts
  } do
    Bypass.expect_once(bypass, "GET", "/v1/me/recommendations", fn conn ->
      query = Plug.Conn.fetch_query_params(conn).query_params

      assert query["ids"] == "seed-1,seed-2"
      assert query["include"] == "albums"
      assert ["user-token"] = Plug.Conn.get_req_header(conn, "music-user-token")
      assert [_developer_token] = Plug.Conn.get_req_header(conn, "authorization")

      json(conn, %{"data" => []})
    end)

    assert {:ok, %{"data" => []}} =
             AppleMusicAPI.get_recommendations(
               Keyword.merge(opts,
                 user_token: "user-token",
                 ids: ["seed-1", "seed-2"],
                 include: ["albums"]
               )
             )
  end

  test "catalog search serializes resource types and keeps supported query options", %{
    bypass: bypass,
    opts: opts
  } do
    Bypass.expect_once(bypass, "GET", "/v1/catalog/us/search", fn conn ->
      query = Plug.Conn.fetch_query_params(conn).query_params
      assert query["term"] == "Beach Bunny"
      assert query["types"] == "songs,albums"
      assert query["limit"] == "10"
      assert query["offset"] == "5"
      assert query["l"] == "en-US"

      json(conn, %{"results" => %{}})
    end)

    assert {:ok, %{"results" => %{}}} =
             AppleMusicAPI.search_catalog(
               "Beach Bunny",
               Keyword.merge(opts, types: ["songs", "albums"], limit: 10, offset: 5, l: "en-US")
             )
  end

  test "next pages only accept Apple relative API paths", %{bypass: bypass, opts: opts} do
    Bypass.expect_once(bypass, "GET", "/v1/catalog/us/charts", fn conn ->
      query = Plug.Conn.fetch_query_params(conn).query_params
      assert query["types"] == "songs"
      assert query["offset"] == "20"
      assert query["limit"] == "10"
      json(conn, %{"results" => %{}})
    end)

    assert {:ok, %{"results" => %{}}} =
             AppleMusicAPI.get_next_page(
               "/v1/catalog/us/charts?types=songs&offset=20",
               Keyword.merge(opts, limit: 10)
             )

    assert {:error, :invalid_next_page} =
             AppleMusicAPI.get_next_page("https://attacker.example/v1/me/library/songs", opts)
  end

  test "compatibility mappings fetch the matching catalog resource", %{bypass: bypass, opts: opts} do
    Bypass.expect_once(bypass, "GET", "/v1/catalog/us/albums", fn conn ->
      query = Plug.Conn.fetch_query_params(conn).query_params
      assert query["ids"] == "album-1,album-2"
      json(conn, %{"data" => []})
    end)

    assert {:ok, %{"data" => []}} = AppleMusicAPI.get_new_releases(["album-1", "album-2"], opts)
  end

  defp json(conn, body) do
    conn
    |> Plug.Conn.put_resp_content_type("application/json")
    |> Plug.Conn.resp(200, Jason.encode!(body))
  end
end
