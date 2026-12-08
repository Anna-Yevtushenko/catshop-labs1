# Cache report

I cached pip packages in GitHub Actions. The cache key uses the runner OS and
the contents of `requirements.txt` and `requirements-dev.txt`, so it changes
when dependencies change.

| Run | Cache result | Test job time |
| --- | --- | --- |
| Cold | cache miss; saved `pip-Linux-4bf497b2de56fe878be15bbb330d1759074719f0d99051fb8ed8d54755e0c408` | 11 s |
| Warm | cache hit; restored the same key | 11 s |

On the warm run, GitHub restored downloaded pip packages instead of fetching them again. Both full jobs took 11 seconds because this project has few dependencies and runner setup took most of the time.
