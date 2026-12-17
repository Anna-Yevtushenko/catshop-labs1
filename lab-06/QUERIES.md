# Lab 6: PromQL queries

Run these in https://grizik.tech/obs/vmui/ after deployment and replace the
pending results with the observed values and observation time. The course
platform adds `student`, `env`, and `copy` labels. Allow up to a minute for
new samples to appear, and generate traffic over the query window first.

## Error rate by environment (server errors per second)

```promql
sum by (env) (rate(app_errors_total{student="Anna-Yevtushenko"}[5m]))
```

Observed result on 17 December 2026: integration 0 errors/s and prod 0
errors/s over the displayed five-minute window.

## Request latency p95, by environment (seconds)

```promql
histogram_quantile(0.95, sum by (env, le) (rate(app_request_seconds_bucket{student="Anna-Yevtushenko"}[5m])))
```

Observed result on 17 December 2026: integration 0.00925 s and prod
0.00475 s. Integration had the higher estimated p95 at that moment. The
estimate depends on bucket boundaries and traffic volume, so this observation
does not establish a persistent performance difference.

## How many requests per second does each environment receive?

```promql
sum by (env) (rate(app_requests_total{student="Anna-Yevtushenko"}[5m]))
```

Observed result on 17 December 2026: integration approximately 0.07667
requests/s and prod approximately 0.06667 requests/s over the five-minute
window. These values include metrics scrapes and other requests, not only
shop traffic.

## Scrape verification (one result per copy, deliberately not aggregated)

```promql
scrape_samples_scraped{student="Anna-Yevtushenko"}
```

The platform check reported four series with at least 50 samples per target.
Inspect target errors at
https://grizik.tech/obs/api/v1/targets if a target is missing.
