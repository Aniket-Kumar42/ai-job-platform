# Custom Puppet function.
# Input : ['web1', 'web2'], 80
# Output: "    server web1:80;\n    server web2:80;"
function platform::upstream_servers(Array[String] $hosts, Integer $port) >> String {
  $lines = $hosts.map |$h| { "    server ${h}:${port};" }
  join($lines, "\n")
}
