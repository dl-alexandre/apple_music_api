# Changelog

## 0.4.0 (2026-12-18)

### Added
- Add catalog search hints and suggestions, playlist track and station lookups, single recommendation lookup, and compatibility names for the former `apple_music_feed` catalog calls.
- Add `get_next_page/2` for following Apple-provided relative pagination paths safely.

### Changed
- Expand chart query support to localization, chart, genre, limit, offset, and Apple chart modifiers.
- Normalize recommendation list options and retain the Music User Token header for personalized requests.

## 0.3.1 (2026-12-18)

### Security

- Raise the minimum Req, JOSE, Mint and HPAX versions to exclude releases with known advisories.

## 0.3.0 (2026-06-10)

### Changed
- Narrowed token-generation `rescue` to expected error types so programmer errors propagate.

### Fixed
- Include CHANGELOG.md and LICENSE in the published Hex package.

## 0.2.0 (2026-06-09)

- Coordinated version bump across all packages; added missing documentation

## 0.1.0 (2025-04-13)

- Initial release
- Apple Music catalog, charts, and user library client
- JWT token generation and token caching
