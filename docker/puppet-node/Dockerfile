# A "server" for Puppet to configure: plain Debian with the Puppet agent installed.
# NOTE: apt lists are deliberately NOT deleted, because Puppet's package
# resource runs "apt-get install" and needs the package index.
FROM debian:12-slim
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
 && (apt-get install -y --no-install-recommends puppet-agent || apt-get install -y --no-install-recommends puppet) \
 && apt-get install -y --no-install-recommends ca-certificates procps \
 && puppet --version
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
