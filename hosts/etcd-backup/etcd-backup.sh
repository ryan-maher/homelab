#!/bin/bash
set -euo pipefail
DEST=/var/backups/etcd
KEEP_DAYS=14
TS=$(date +%Y%m%d-%H%M%S)
HOST=$(hostname -s)

CID=$(crictl ps --name '^etcd$' -q | head -1)
[ -n "$CID" ] || { echo "etcd container not found" >&2; exit 1; }

install -d -m 700 "$DEST"

# /var/lib/etcd inside the container is the same folder on the host
crictl exec "$CID" etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /var/lib/etcd/backup-tmp.db

mv /var/lib/etcd/backup-tmp.db "$DEST/etcd-$HOST-$TS.db"
tar czf "$DEST/pki-$HOST-$TS.tar.gz" -C /etc/kubernetes pki
chmod 600 "$DEST"/*

find "$DEST" -type f -mtime +"$KEEP_DAYS" -delete
echo "saved $DEST/etcd-$HOST-$TS.db"
