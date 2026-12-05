# AI Recommendation & Skills Platform: DevOps Extension

Automated infrastructure, configuration management and monitoring for the **AI Recommendation & Skills Platform** (a resume and job-skill matching web app) using **Terraform, Puppet, Docker, Nginx and Nagios**.

The whole system runs locally on Docker Desktop. No cloud account is needed.

> Course project for **INT 333 - DevOps Advance Configuration Management**, Lovely Professional University.

---

## What this project does

| Tool | Role in the project |
|---|---|
| **Terraform** | Creates the Docker network, volume, images and 7 containers from code (variables, outputs, a reusable module, `dev`/`prod` workspaces) |
| **Puppet** | Configures the load balancer and two web nodes (module with classes, EPP templates, Facter facts and a custom function). Re-applies every 60 seconds and reverts manual changes |
| **Docker** | Packages the Node.js API and runs MongoDB |
| **Nginx** | Load balancer in front of two web nodes (round robin) |
| **Nagios** | Monitors 6 hosts and 6 services with soft and hard states |

## Architecture

![Architecture](docs/architecture.png)

```
Browser -> lb (Nginx) -> web1 -> backend1 -> MongoDB
                      -> web2 -> backend2 -> MongoDB

Terraform creates everything | Puppet configures lb, web1, web2 | Nagios monitors all
```

## Project structure

```
.
├── app/
│   ├── backend/            Node.js/Express API (stand-in; replace with your own)
│   └── frontend/           Static frontend served by the web nodes
├── docker/puppet-node/     Image for the servers that Puppet configures
├── terraform/              main.tf, variables.tf, outputs.tf, modules/puppet_node
├── puppet/
│   ├── manifests/site.pp   Entry point (chooses classes by node role)
│   └── modules/platform/   manifests/, templates/, functions/
├── nagios/conf.d/          Nagios hosts, services and commands
├── docker-compose.yml      Baseline: API + MongoDB only
├── SETUP_GUIDE.md          Detailed step-by-step guide
└── README.md
```

## Prerequisites

- macOS (or any OS supported by Docker Desktop), with at least 8 GB RAM
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (running)
- [Terraform](https://developer.hashicorp.com/terraform/install) 1.5 or later
- Git
- Apple Silicon only: Rosetta (`softwareupdate --install-rosetta --agree-to-license`), because the Nagios image is amd64

```
docker --version
docker compose version
terraform -version
```

## Quick start

```
git clone https://github.com/<your-username>/<your-repo>.git
cd <your-repo>/terraform

terraform init
terraform workspace new dev
terraform apply        # type: yes
```

The first run takes a few minutes (images are built and downloaded). Wait about one minute afterwards for Puppet to configure the nodes.

| URL | What it is |
|---|---|
| http://localhost:8080 | The application, served through the Nginx load balancer |
| http://localhost:8081 | Nagios web interface (user `nagiosadmin`, password `nagios123`) |

Check that load balancing works (the answer alternates between `web1` and `web2`):

```
curl -s localhost:8080/node-info
curl -s localhost:8080/node-info
```

## Useful commands

```
# Watch Puppet configure a node
docker logs -f aijp-dev-web1

# See running containers
docker ps

# Stop everything without deleting it
docker stop $(docker ps -q --filter name=aijp-dev)

# Start it again
docker start aijp-dev-mongo aijp-dev-backend1 aijp-dev-backend2 aijp-dev-web1 aijp-dev-web2 aijp-dev-lb aijp-dev-nagios

# Remove everything
terraform destroy

# Second environment (ports 9080 and 9081)
terraform workspace new prod
terraform apply
```

## Try it

- **Puppet drift correction:** edit `/etc/nginx/conf.d/platform.conf` inside `web1` (`docker exec -it aijp-dev-web1 bash`); Puppet restores the file within 60 seconds.
- **Failover:** `docker stop aijp-dev-web1`, then request the page again. `web2` answers.
- **Nagios soft/hard states:** `docker stop aijp-dev-backend1` and watch the service go from SOFT to HARD critical in the Nagios Services page (about 3 minutes). Start it again with `docker start aijp-dev-backend1`.

## Using your own application

1. Replace `app/backend/` with your Node/Express backend. It must listen on `PORT`, read `MONGO_URL`, and expose `GET /health` (200 when healthy, 503 when not).
2. Build your React app and copy the build output into `app/frontend/`. Call the API with relative paths starting with `/api/`.
3. Run `terraform apply` again to rebuild the image.

## Troubleshooting

| Problem | Fix |
|---|---|
| Terraform cannot connect to Docker | Start Docker Desktop. If it still fails: `terraform apply -var="docker_host=unix:///Users/<you>/.docker/run/docker.sock"` |
| 502 Bad Gateway right after start | Puppet or the API is still starting. Wait about a minute |
| Nagios shows only `localhost` | Check `docker exec aijp-dev-nagios grep cfg_dir /opt/nagios/etc/nagios.cfg` and confirm the `conf.d` folder is loaded |
| Port already in use | Stop what uses 8080 or 8081, or change `local.port_map` in `terraform/main.tf` |

More detail is in [SETUP_GUIDE.md](SETUP_GUIDE.md).

## Limitations

- Runs on a single machine, so real network or hardware failures are not shown.
- Puppet runs in standalone (`puppet apply`) mode instead of a separate Puppet master.
- The application included here is a simple stand-in for the full AI platform.
- Basic security only; the Nagios password is a plain Terraform variable.

## Future scope

Deploy the same Terraform workflow to AWS, add a real Puppet master, Prometheus and Grafana, a CI/CD pipeline, and Kubernetes.

## Author

**[Your Name]**, Reg. No. [Registration Number], B.Tech. (Computer Science and Engineering), Lovely Professional University
