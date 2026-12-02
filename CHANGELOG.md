# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-01

### Added
- `ComicInfo::Metron.new(recorder:)`: an object answering `record(url:, body:)`, handed each response Metron answers with, parsed, such as [comicinfo-local](https://github.com/veganstraightedge/comicinfo-local)'s recorder, to keep. Refused requests aren't handed to it

## [0.2.0] - 2026-11-28

### Added
- `ComicInfo::Metron#issue_at(url)`: the issue whose Metron page is a URL, such as one a person pasted. It's `nil` for any other URL. The page's slug can't be looked up in Metron's API, so its number and series words are searched for, and the issue whose page it is is kept
- `ComicInfo::Metron::NoIssueError`: a Metron issue page whose issue couldn't be found, with its `url`

## [0.1.0] - 2026-11-28

### Added
- `ComicInfo::Metron`, a metadata source for [Metron](https://metron.cloud). `matches(issue)` finds the issue with the comic's number in every series whose name contains the comic's series, narrowed to its cover year when the comic has a year, ranked by series name then cover year. `issue(match)` reads the picked issue into a `ComicInfo::Issue`: series, volume, title, cover year and month, publisher, imprint, summary, genres, credits by role, characters, teams, story arcs, and its Metron page
- `ComicInfo::Metron::HTTPError` and `ComicInfo::Metron::InvalidIssueIDError`: an HTTP error status, such as 401 for a wrong token, or a match ID that isn't a Metron issue ID
- A live API spec, run against the real Metron API when `METRON_TOKEN` is set and skipped when it isn't
