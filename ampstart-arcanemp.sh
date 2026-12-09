#!/bin/sh

# /ampstart.sh sources this file as root after creating the dynamic AMP user.
# ArcaneMP resolves these two directories beside its executable, while AMP's
# durable application data belongs on the /AMP mount.
install -d -m 0755 -o "${AMPUSERID}" -g "${AMPGROUPID}" \
  /AMP/arcanemp \
  /AMP/arcanemp/resources \
  /AMP/arcanemp/logs \
  /AMP/arcanemp/data \
  /AMP/arcanemp/.packages

ln -sfn /AMP/arcanemp/resources /opt/arcanemp/resources
ln -sfn /AMP/arcanemp/.packages /opt/arcanemp/.packages
