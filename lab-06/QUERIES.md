# Lab 6: PromQL queries

Run these in https://grizik.tech/obs/vmui/ after deployment and replace the
pending results with the observed values and observation time. The course
platform adds `student`, `env`, and `copy` labels. Allow up to a minute for
new samples to appear, and generate traffic over the query window first.

## Error rate by environment (server errors per second)

```promql
sum by (env) (rate(app_errors_total{student="Anna-Yevtushenko"}[5m]))
```

Observed result: pending deployment and a controlled server error. No series
before the first server error is different from a measured zero.

## Request latency p95, by environment (seconds)

```promql
histogram_quantile(0.95, sum by (env, le) (rate(app_request_seconds_bucket{student="Anna-Yevtushenko"}[5m])))
```

Observed result: pending deployment and representative traffic. Histogram
quantiles are estimates affected by the bucket boundaries and sample count.

## How many requests per second does each environment receive?

```promql
sum by (env) (rate(app_requests_total{student="Anna-Yevtushenko"}[5m]))
```

Observed result: pending deployment and deliberately different traffic in the
two environments.

## Scrape verification (one result per copy, deliberately not aggregated)

```promql
scrape_samples_scraped{student="Anna-Yevtushenko"}
```

Expected: four series, each greater than zero. Inspect target errors at
https://grizik.tech/obs/api/v1/targets if a target is missing.
