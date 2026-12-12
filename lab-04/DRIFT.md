# Drift check

I stopped `catshop-web-0` through the Docker API, outside Terraform. The
proxy continued to answer `GET /health` with `200` because its upstream pool
still contained `catshop-web-1`. The proxy retried the other backend because
`proxy_next_upstream error timeout http_502 http_503 http_504;` handles a
failed connection and `proxy_connect_timeout 1s;` keeps that retry inside the
request.

Terraform refreshed its state from the Docker API and noticed that the stopped
web container was missing from reality. The plan reported exactly one resource
to restore:

```
Plan: 1 to add, 0 to change, 0 to destroy.
```

`terraform apply -auto-approve` recreated the missing web replica. The proxy
then answered `/health` with `200` again and `/whoami` returned two names.
Terraform knew about the drift
because the Docker provider refreshes the real container state before planning.
The state alone is not treated as proof that the container is still running.

No state file is committed. State is held by the `cloud {}` backend in the HCP
Terraform workspace `anna-ci-cd/lab-04`.
