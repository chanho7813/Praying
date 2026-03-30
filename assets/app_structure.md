# 기도 앱 (Praying) 페이지 구조

## 메인 — MainPage (main.dart)
```
Scaffold
├─ AppBar(toolbarHeight: 0)
├─ body: IndexedStack (6탭)
│   ├─ [0] PrayerListPage(category: 'praise')      ── 찬양
│   ├─ [1] PrayerListPage(category: 'thanks')       ── 감사
│   ├─ [2] IntercessGroupListPage()                  ── 중보기도
│   ├─ [3] PrayerListPage(category: 'confession')    ── 고백
│   ├─ [4] PrayerListPage(category: 'petition')      ── 간구
│   └─ [5] SettingsPage()                            ── 설정
└─ BottomNavigationBar (6탭)
```

## PrayerListPage (찬양/감사/고백/간구 공통)
```
Scaffold
└─ body: SingleChildScrollView
    └─ Column
        ├─ PageHeader (제목 + 부제 + 아이콘)
        ├─ 태그 필터 칩 (Wrap)
        ├─ 카운트 + 추가(+) 버튼 Row
        └─ 기도 카드들 (Container → 제목/내용/BibleVerseCard/날짜)
```

## IntercessGroupListPage (중보기도 그룹 목록)
```
Scaffold
└─ body: SingleChildScrollView
    └─ Column
        ├─ PageHeader (제목 + 부제 + 아이콘)
        └─ 그룹 카드들 (Container → 그룹명 + 인원수 + 기도수)
            └─ onTap → Navigator.push(IntercessDetailPage)
```

## IntercessDetailPage (중보기도 상세)
```
Scaffold
├─ appBar: detailAppBar (← 화살표 + 그룹명)
└─ body: Column
    ├─ CategoryChipFilter (전체/이름별 탭)
    └─ Expanded(SingleChildScrollView)
        ├─ 카운트 + 추가(+) 버튼 Row
        └─ 기도 카드들 (Container → 제목/체크/⋮메뉴/내용/BibleVerseCard/날짜)
```

## AddPrayerPage (기도 추가/편집)
```
Scaffold
├─ appBar (추가/편집 모드)
└─ body: SingleChildScrollView
    └─ Column
        ├─ 제목 TextField
        ├─ 내용 TextField
        ├─ 태그 선택 칩
        └─ 감지된 성경 구절 카드들
```

## SettingsPage (설정)
```
Scaffold
└─ body: SingleChildScrollView
    └─ Column
        ├─ PageHeader
        ├─ 언어 선택 항목
        ├─ 테마 선택 항목
        └─ 버전 정보
```
