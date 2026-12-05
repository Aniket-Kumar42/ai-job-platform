# Web node: installs Nginx, serves the frontend and proxies /api to a backend.
class platform::webserver (
  String  $backend_host,
  Integer $backend_port = 5000,
  String  $web_root     = '/srv/frontend',
) {
  $node_name = $facts['networking']['hostname']

  package { 'nginx':
    ensure => installed,
  }

  # Remove the default site so our config is the only one listening on port 80
  file { '/etc/nginx/sites-enabled/default':
    ensure  => absent,
    require => Package['nginx'],
    notify  => Service['nginx'],
  }

  file { '/etc/nginx/conf.d/platform.conf':
    ensure  => file,
    content => epp('platform/web.conf.epp', {
      'node_name'    => $node_name,
      'backend_host' => $backend_host,
      'backend_port' => $backend_port,
      'web_root'     => $web_root,
    }),
    require => Package['nginx'],
    notify  => Service['nginx'],
  }

  # Containers have no systemd, so we use the classic init-script provider.
  service { 'nginx':
    ensure   => running,
    require  => Package['nginx'],
  }
}

