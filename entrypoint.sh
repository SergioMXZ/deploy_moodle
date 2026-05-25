#!/bin/bash
set -e

# Iniciar cron en background
service cron start

# Iniciar Apache en foreground
exec apache2-foreground
