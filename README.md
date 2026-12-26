# KoreanHolidays

[![CI](https://github.com/iyulab/KoreanHolidays.NET/actions/workflows/ci.yml/badge.svg)](https://github.com/iyulab/KoreanHolidays.NET/actions/workflows/ci.yml)
[![NuGet](https://img.shields.io/nuget/v/KoreanHolidays.svg)](https://www.nuget.org/packages/KoreanHolidays/)
[![NuGet Downloads](https://img.shields.io/nuget/dt/KoreanHolidays.svg)](https://www.nuget.org/packages/KoreanHolidays/)
[![.NET](https://img.shields.io/badge/.NET-8.0%20%7C%209.0%20%7C%2010.0-512BD4.svg)](https://dotnet.microsoft.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

대한민국 공휴일(대체공휴일 포함)을 런타임 의존성 없이 조회하는 .NET 라이브러리. **net8.0 / net9.0 / net10.0** 멀티타깃, 외부 의존성 없음(BCL only).

데이터 출처: [hyunbinseo/holidays-kr](https://github.com/hyunbinseo/holidays-kr) — 우주항공청 발표 **월력요항** 기반.

## API 요약

| 멤버 | 설명 |
|------|------|
| `IsPublicHoliday(DateOnly)` | 공휴일 여부 (미지원 연도 → `ArgumentOutOfRangeException`) |
| `GetHolidays(DateOnly)` | 해당 날짜의 공휴일 목록 (없으면 빈 리스트) |
| `TryGetHolidays(DateOnly, out …)` | 예외 없이 분기 — 미지원 연도/비공휴일이면 `false` |
| `GetHolidays(int year)` | 연도 전체 공휴일 (날짜 오름차순) |
| `GetHolidaysInRange(DateOnly, DateOnly)` | 기간(양끝 포함) 공휴일 (날짜 오름차순) |
| `MinYear` / `MaxYear` / `IsSupportedYear(int)` | 지원 범위 (현재 2018~2027) |

## 설치

```bash
dotnet add package KoreanHolidays
```

## 사용

```csharp
using System;
using System.Linq;
using KoreanHolidays;

// 공휴일 여부
KHolidays.IsPublicHoliday(new DateOnly(2026, 1, 1));  // true
KHolidays.IsPublicHoliday(new DateOnly(2026, 1, 2));  // false

// 공휴일 명칭들 (같은 날 복수 가능)
KHolidays.GetHolidays(new DateOnly(2025, 5, 5))
    .Select(h => h.Name);                              // ["어린이날", "부처님 오신 날"]

// 대체공휴일 정보
var sub = KHolidays.GetHolidays(new DateOnly(2026, 8, 17)).Single();
sub.IsSubstitute;    // true
sub.SubstituteFor;   // "광복절"

// 예외 없이 분기 (Try 패턴)
if (KHolidays.TryGetHolidays(new DateOnly(2026, 1, 1), out var holidays)) { /* ... */ }

// 연도 / 기간 조회
KHolidays.GetHolidays(2026);
KHolidays.GetHolidaysInRange(new DateOnly(2026, 1, 1), new DateOnly(2026, 12, 31));

// 지원 범위
KHolidays.MinYear;  // 2018
KHolidays.MaxYear;  // 2027
KHolidays.IsSupportedYear(2030);  // false
```

## 동작 정책

- 입력은 시간대 없는 `DateOnly`로 받는다. `DateTime`에서 변환: `DateOnly.FromDateTime(kstDateTime)`.
- 데이터 범위 밖 연도는 "공휴일 없음"이 아니라 "알 수 없음"으로 취급한다.
  단정 API(`IsPublicHoliday`, `GetHolidays`)는 `ArgumentOutOfRangeException`을 던지고,
  `TryGetHolidays`는 `false`를 반환한다.
- 데이터는 패키지에 내장되어 있고 실행 중에 갱신되지 않는다.
  - **해가 바뀌기 전에 새 해가 포함된 버전으로 올려야 한다.** 올리지 않으면 새해 첫날부터 위의 "알 수 없음" 정책이 적용된다.
    다음 월력요항은 보통 전년도 중반에 발표된다.
  - 임시공휴일은 발표 후 새 버전이 게시되고 그 버전으로 올려야 반영된다.
- 2026년부터 노동절(5월 1일)과 제헌절(7월 17일)이 법정공휴일로 포함된다 (2025년 공휴일법 개정 반영).

## 데이터 갱신

원본 리포에 새 연도나 임시공휴일이 추가되면:

```bash
tools/sync-upstream.sh          # 원본을 받아 데이터 파일과 C# 코드를 갱신
tools/sync-upstream.sh --check  # 비교만 (다르면 종료 코드 1)
```

[Data freshness](.github/workflows/data-freshness.yml) 워크플로가 매주 비교하고, 원본과 다르면 실패한다.

## 라이선스

MIT
