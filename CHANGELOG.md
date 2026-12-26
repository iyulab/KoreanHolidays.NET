# Changelog

형식은 [Keep a Changelog](https://keepachangelog.com/ko/1.1.0/), 버전은 [Semantic Versioning](https://semver.org/lang/ko/)을 따릅니다.

## [Unreleased]

## [0.2.0] - 2026-12-26

### 추가

- 2027년 공휴일 24건(대체공휴일 7건 포함). 지원 범위가 2018~2027년이 되었습니다.
  이전 버전은 2027년 날짜에 `ArgumentOutOfRangeException`을 던집니다.

### 변경

- 원본의 표기 통일에 맞춰 공휴일 명칭이 바뀌었습니다. `Name`이나 `SubstituteFor`를 문자열로 비교하는 코드는 고쳐야 합니다. 날짜는 바뀌지 않았습니다.
  - `3ㆍ1절` → `3·1절` (가운뎃점이 U+318D에서 U+00B7로), `대체공휴일(3ㆍ1절)` → `대체공휴일(3·1절)`
  - `제22대국회의원선거` → `제22대 국회의원선거`

## [0.1.0] - 2026-06-19

- 첫 버전. 2018~2026년 공휴일 조회.
