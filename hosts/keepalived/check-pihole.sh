#!/bin/bash
# Healthy if this node's Pi-hole answers its own name
dig +time=2 +tries=1 @192.168.0.10 pi.hole | grep -q 'status: NOERROR'
