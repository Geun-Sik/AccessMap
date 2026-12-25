# AccessMap — 전국 생활 인프라 공간 접근성

공공데이터 정류장·일반/종합병원 분류와 주민등록인구·시군구 경계의 실제 스냅샷을 결합한 데이터 엔지니어링 포트폴리오입니다.

## 데이터와 검증

* 국토교통부 전국 버스정류장 위치정보: https://www.data.go.kr/data/15067528/fileData.do (2026-11-09). 227,102개 원본·유효 정류장, 중복·좌표 제외 0.
* 소상공인시장진흥공단 상가(상권)정보: https://www.data.go.kr/data/15083033/fileData.do (2026-09-30). 전체 2,753,778개 중 보건의료 57,774개, 일반병원·종합병원 1,671개. HIRA 병원 인허가나 응급실 데이터가 아니며 실제 진료 가능 여부, 의료시설 규모, 서비스 품질을 나타내지 않습니다.
* 행정안전부 주민등록인구 https://jumin.mois.go.kr/statMonth.do (2026-06; 51,091,769명), 2025 시군구 경계 252개. 경계 및 인구 입력은 KoreaPopulationAtlas의 dist 구축 결과를 사용합니다. 기준일·행정구역 차이가 있으므로 최신 통계라고 주장하지 않습니다.
* 공간 표본 16,130개: 근사 2.5km 등간격 육지 표본, 작은 지역은 내부 대표점 한 개로 보완. 인구는 참고값이며 가중되지 않습니다. 구면 단위벡터 KD-tree 최근접 직선거리(하버사인과 동등) 계산; 실제 도보·차량 이동시간이 아닙니다.

## Pipeline

Publisher snapshot → raw SHA-256 → coordinate and ID validation → KD-tree on 3D unit sphere + polygon sampling → SQLite transaction/reconciliation → aggregate static JSON + local read-only API → SVG choropleth and region ranking. Public JSON contains only region aggregates and sampling coordinates/distances, not individual facility IDs or names. Exact raw hashes and counts are recorded in public manifest.

## Run

Node.js 22.13+ (tested on 24). No npm dependencies.
```sh
node --test geo.test.mjs
node etl.mjs <bus_csv> <market_stage_csv> <district_topojson> <population_csv>
node server.mjs
```
The source CSV files are not checked in. Download the first via the official data.go.kr file page or run the PowerShell download script on Windows. For the second, obtain the publisher CSV archive and use MarketAtlas processing pipeline to build its stage CSV; see https://github.com/Geun-Sik/MarketAtlas. District and population inputs use the KoreaPopulationAtlas dist build: https://github.com/Geun-Sik/KoreaPopulationAtlas. ETL requires the full nationwide dataset and count reconciliation; it refuses unexpectedly small input. The SQLite mart and raw inputs are ignored by git.

Local dashboard http://127.0.0.1:8111/ (loopback only), read-only API: `GET /api/summary`, `GET /api/region/{code}`. Public website uses static snapshot `access-data.json`; no local DB or service exposed. Standalone web preview: serve the public folder using a static web server. No CDN dependency, no external map tile requests.

## Known limitations

No route travel time, GTFS scheduling, patient flows, live bus arrival or emergency care coverage. Grid samples represent approximate geography not residence coordinates. Differences in publisher date, category completeness and boundary date are explicit. Not for medical guidance or emergency navigation. The public dataset is a derived aggregate of attributed public sources.

