# Load balancer node: Nginx that spreads requests across the web nodes.
class platform::loadbalancer (
  Array[String] $upstreams,
  Integer       $port = 80,
) {
  # Custom function (see functions/upstream_servers.pp)
  $upstream_lines = platform::upstream_servers($upstreams, $port)

  package { 'nginx':
    ensure => installed,
  }

  file { '/etc/nginx/sites-enabled/default':
    ensure  => absent,
    require => Package['nginx'],
    notify  => Service['nginx'],
  }

  file { '/etc/nginx/conf.d/lb.conf':
    ensure  => file,
    content => epp('platform/lb.conf.epp', {
      'upstream_lines' => $upstream_lines,
    }),
    require => Package['nginx'],
    notify  => Service['nginx'],
  }

  service { 'nginx':
    ensure   => running,
    require  => Package['nginx'],
  }
}
