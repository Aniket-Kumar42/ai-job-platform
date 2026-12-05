# Applied to every node: common packages and a file describing the node.
class platform::base {
  $role = $facts['node_role'] ? {
    undef   => 'unknown',
    default => $facts['node_role'],
  }

  $memory_mb = $facts['memory']['system']['total_bytes'] / 1048576

  package { 'curl':
    ensure => installed,
  }

  file { '/etc/platform-info':
    ensure  => file,
    content => epp('platform/platform-info.epp', {
      'role'      => $role,
      'hostname'  => $facts['networking']['hostname'],
      'os'        => $facts['os']['name'],
      'memory_mb' => $memory_mb,
    }),
  }
}
