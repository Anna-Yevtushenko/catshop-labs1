# Cost estimate — DigitalOcean

This configuration is intentionally validated only; it is not applied. The
estimate below is for one idle month in `fra1`, with no optional backups,
additional storage, or traffic overages.

| Resource | Quantity | Monthly cost | Subtotal |
|---|---:|---:|---:|
| VPC | 1 | $0.00 | $0.00 |
| Basic Droplet, 1 vCPU / 1 GiB | 2 | $6.00 | $12.00 |
| Regional Load Balancer | 1 | $12.00 | $12.00 |
| Managed PostgreSQL, 1 vCPU / 1 GiB | 1 | $15.15 | $15.15 |
| **Total at rest** |  |  | **$39.15/month** |

The managed PostgreSQL cluster is the single most expensive line at $15.15 per
month. I expected the load balancer to be the largest fixed cost, but the
database costs more even before it stores application data.

The two 1 GiB Basic Droplets are priced at $6 each per month. DigitalOcean
lists its regional load balancer at $12 per month and the smallest managed
database node at $15.15 per month; actual costs can rise with extra storage,
backups, or outbound traffic.

Sources: [Droplet pricing](https://www.digitalocean.com/pricing/droplets),
[Load Balancer pricing](https://www.digitalocean.com/pricing/load-balancers),
[Managed Database pricing](https://www.digitalocean.com/pricing/managed-databases).
