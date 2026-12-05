# Entry point. Facts such as node_role come from FACTER_* environment
# variables that Terraform sets on each container.
node default {
  include platform::base

  case $facts['node_role'] {
    'web': {
      class { 'platform::webserver':
        backend_host => $facts['backend_host'],
      }
    }
    'lb': {
      class { 'platform::loadbalancer':
        upstreams => split($facts['upstreams'], ','),
      }
    }
    default: {
      notice('No node_role fact set, only the base class is applied')
    }
  }
}
