# AI Recommendation & Skills Platform: DevOps Extension

Automated infrastructure, configuration management and monitoring for the AI Recommendation & Skills Platform (MERN) using **Terraform, Puppet, Docker, Nginx and Nagios**, with GitHub Actions for CI.

Everything runs locally on Docker Desktop. No cloud account is needed.

**Start here: [SETUP_GUIDE.md](SETUP_GUIDE.md)**

```
Browser -> Nginx load balancer (Puppet) -> web1 / web2 (Puppet) -> backend1 / backend2 -> MongoDB
                         Nagios monitors every box above
        Terraform creates all containers, the network and the volume
```

| Folder | Purpose |
|---|---|
| `app/` | Application (stand-in backend and frontend; swap in your real code) |
| `docker/puppet-node/` | Image for the "servers" that Puppet configures |
| `terraform/` | Infrastructure as Code (network, containers, module, workspaces) |
| `puppet/` | Puppet module `platform` (classes, template files, custom function) |
| `nagios/conf.d/` | Nagios hosts, services and commands |
| `.github/workflows/` | CI pipeline |
