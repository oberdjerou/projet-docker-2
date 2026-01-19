#!/bin/bash

# Configuration Postfix
postfix start

# Configuration Dovecot
dovecot

echo "Services mail démarrés - Postfix et Dovecot"

# Garder le conteneur actif
tail -f /var/log/syslog
