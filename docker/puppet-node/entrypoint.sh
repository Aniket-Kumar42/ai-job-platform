#!/bin/bash
# Runs Puppet once at start, then every 60 seconds (like a Puppet agent's
# pull cycle), so any manual change to a managed file is reverted.
LOG=/var/log/puppet-apply.log

run_puppet() {
  puppet apply --modulepath=/etc/puppet-code/modules /etc/puppet-code/manifests/site.pp 2>&1 | tee -a "$LOG"
}

echo "[entrypoint] first Puppet run (role=${FACTER_node_role})"
run_puppet

( while true; do
    sleep 60
    echo "[entrypoint] scheduled Puppet run"
    run_puppet
  done ) &

mkdir -p /var/log/nginx
touch /var/log/nginx/access.log /var/log/nginx/error.log
exec tail -F /var/log/nginx/access.log /var/log/nginx/error.log
