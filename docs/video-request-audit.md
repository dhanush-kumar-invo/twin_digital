# Higgsfield request and reference audit

Read-only reconstruction from the retained manifests, command transcripts and local files. No failed request was retried during this audit. HTTPS signed storage URLs are omitted. Times are Asia/Kolkata when recorded. Repeated GET polls are grouped by job because the console output did not retain per-call time or a complete numbered list. The first four accepted clips were already recorded when the available command history began.

| Time on 8 Dec 2026 unless noted | Endpoint | Result | Accepted clips / 10 | Cost |
|---|---|---|---:|---|
| Exact time UNKNOWN, earlier records | POST Kling image-to-video and related media transfer | S1 and S3 completed. Individual call timestamps and polling counts unavailable. | 2 / 10 | not reported |
| 00:39:52 | POST Kling image-to-video and related media transfer | S2 accepted and completed. Individual upload, polling and download times unavailable. | 3 / 10 | not reported |
| 01:27:17 | POST Kling image-to-video and related media transfer | S4 accepted and completed. Individual upload, polling and download times unavailable. | 4 / 10 | not reported |
| Before 12:47:15 | POST /files/generate-upload-url | Signed URL returned for S4b | 4 / 10 | not reported |
| Before 12:47:15 | PUT returned upload URL | S4b reference uploaded | 4 / 10 | not reported |
| 12:47:15 | POST /kling-video/v4.0/image-to-video | S4b queued | 5 / 10 | not reported |
| 12:47–12:52, each poll time UNKNOWN | GET /requests/01a25483-949b-77c6-80f2-75d07c483eb5/status | Poll sequence advanced from in progress to completed | 5 / 10 | not reported |
| By 12:52 | GET returned video URL | S4b MP4 written | 5 / 10 | not reported |
| Exact time UNKNOWN, before S5 acceptance | POST /kling-video/v4.0/text-to-video | 403 Forbidden for the 14-second S5 opening | 5 / 10 | not reported |
| Exact time UNKNOWN | GET /requests/01a25483-949b-77c6-80f2-75d07c483eb5/status | Earlier job still completed | 5 / 10 | not reported |
| Exact time UNKNOWN | POST /files/generate-upload-url | S5 candidate URL returned | 5 / 10 | not reported |
| Exact time UNKNOWN | PUT returned upload URL | S5 candidate uploaded | 5 / 10 | not reported |
| Exact time UNKNOWN | POST /kling-video/v4.0/image-to-video | 403 Forbidden for the 14-second S5 opening | 5 / 10 | not reported |
| Immediately before S5 acceptance | POST /files/generate-upload-url | S5 opening URL returned | 5 / 10 | not reported |
| Immediately before S5 acceptance | PUT returned upload URL | S5 opening reference uploaded | 5 / 10 | not reported |
| See UUID timestamp in clip inventory | POST /kling-video/v4.0/image-to-video | Eight-second S5 opening queued | 6 / 10 | not reported |
| After opening acceptance | POST /files/generate-upload-url | First proposed S5 follow-up URL returned | 6 / 10 | not reported |
| After opening acceptance | PUT returned upload URL | First proposed S5 follow-up reference uploaded | 6 / 10 | not reported |
| By 13:17:19 local sidecar time | POST /kling-video/v4.0/image-to-video | 403 Forbidden for first eight-second S5 follow-up | 6 / 10 | not reported |
| After opening acceptance through 16:58, each poll time UNKNOWN | GET /requests/01a2549e-d1ac-7514-abd2-f4929df12278/status | Several polling loops and direct checks. In progress then completed. | 6 / 10 | not reported |
| By 16:58 local sidecar time | GET returned video URL | Eight-second S5 opening MP4 written | 6 / 10 | not reported |
| Exact time UNKNOWN, after S5 review, attempt 1 | POST /files/generate-upload-url | S5b URL returned | 6 / 10 | not reported |
| Same attempt | PUT returned upload URL | S5b reference uploaded | 6 / 10 | not reported |
| Same attempt | POST /kling-video/v4.0/image-to-video | 403 Forbidden for S5b | 6 / 10 | not reported |
| Exact time UNKNOWN, after S5 review, attempt 2 | POST /files/generate-upload-url | S5b URL returned | 6 / 10 | not reported |
| Same attempt | PUT returned upload URL | S5b reference uploaded again | 6 / 10 | not reported |
| Same attempt | POST /kling-video/v4.0/image-to-video | 403 Forbidden for S5b | 6 / 10 | not reported |

The POST and GET API host in the recorded commands was api.higgsfield.ai. All five 403s show the HTTP reason phrase Forbidden. Full response bodies, provider error codes, messages and correlation IDs were unavailable in the retained output. On the final attempt the script inspected the response in memory and printed “no verified additional reason.” The official [Higgsfield Errors and retries page](https://docs.higgsfield.ai/docs/concepts/errors.md) lists 403's typical meaning as “Insufficient balance.” The reason for these specific responses is **UNKNOWN**.

## Upload provenance

The recorded commands show no upload sourced from the user’s YouTube reference or its sampled frames. The local reference is outside the repo. The Git check searched all refs for that filename. [Filesystem and Git output](evidence/video-audit-provenance.txt)

| Upload | Source filename | SHA-256 |
|---|---|---|
| S1, manifest | open-car-front-three-quarter.png | 4621869C28729A1E37E9CB2C595F5487BECE78AE0689F16645990BD4A8737082 |
| S3, manifest | miata-engine-bay.png | 960105C8DC9C9692FFFF58CF90EB7EF1507961EADBA4FD399FC17FA8108AA1A1 |
| S2, manifest | scene-02-start.png | 230215ECFD80CCBD9F3E5DFF679D76CCE0664E6AC6EAD1947E89BBB579456CAF |
| S4, manifest | scene-04-start.png | 74828819D3163B79ECDC9A1BF8AEC2186CE345DA90C1F5148D3D8C28AC298913 |
| S4b | scene-04-review-end.png | 04E869990A64C83D97468DAF926FA9BD4782928ABFC5C89EBDA9E498BA1E84C9 |
| S5 candidate rejected, accepted opening, and first follow-up rejected, three PUTs | s5-engine-only-source.png | 92AB6CF32CEF0ACE1AC068F2F3F9031D8293D36BEE2C82D72D91314F49251577 |
| S5b attempts 1 and 2, two PUTs | S5a-preview.png | 80C8A7892C2E0A3701828DC5E0872C2ECF4CBC3873168C72198D091C242B8890 |
