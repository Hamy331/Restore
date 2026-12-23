# RoundStore API load test

Run from `backend` after installing the backend dependencies and generating the Prisma client. Use Node 22, k6 (tested with 2.4.0) and the PostgreSQL 17 command-line tools with ICU support. Set `K6_BIN` to the k6 executable and `PG_BIN` to the PostgreSQL bin directory if they are not on PATH.

```powershell
$env:PG_BIN = 'C:\Program Files\PostgreSQL\17\bin'
$env:K6_BIN = (Get-Command k6.exe).Source
node --import tsx test/load/run.mjs --smoke
node --import tsx test/load/run.mjs
node --import tsx test/load/run.mjs --stress
```

Each invocation initializes its own password-protected PostgreSQL cluster on loopback in a temporary directory, deploys the migrations and inserts 1,000 listings. It starts the Express app without the regular server jobs. No existing database is reset. The runner stops its own test cluster on normal completion and on handled errors. The fixture API runs in test mode with sandbox payments and no Firebase credentials. Use only with local test data.

A full run includes a one-iteration smoke test followed by 5, 20 and 50 virtual users for 30 seconds each on the same test cluster. Each buyer logs in once, opens a chat once and repeats browsing, saving, messaging and account actions with short pauses. Every tenth VU starting with the first also queries the admin panel. A failed smoke check or an HTTP failure rate above 5% stops escalation. Nonzero exit status signals failed checks, thresholds or runner errors.

The separate `--stress` series uses 500 buyer accounts and runs 100, 200 and 500 VUs after the smoke test. Each run staggers initial logins by 80 ms per user and allows five additional seconds before the 30-second measurement window. A failed login does not trigger retries in this mode. The count of active buyers includes each authenticated VU with a request started in the window once. It is distinct from simultaneous in-flight requests.

The `steady` and `steadyEndpoints` metrics include requests started during those 30 seconds, even if the response arrives during graceful shutdown. The `total` and `endpoints` metrics include ramp-up and completed requests during graceful shutdown. k6 thresholds cover the full run. Compare the two windows separately. The series stops if either window has over 5% HTTP errors.

The console prints the timestamped results directory. To build a Vietnamese report from a complete run, pass that directory to the report script.

```powershell
node test/load/report.mjs test/load/results/<run-id>
```

The local run excludes external network latency, frontend rendering, Socket.IO delivery, production traffic, real payment gateways and AI providers. Keep these limits with any published measurements.
