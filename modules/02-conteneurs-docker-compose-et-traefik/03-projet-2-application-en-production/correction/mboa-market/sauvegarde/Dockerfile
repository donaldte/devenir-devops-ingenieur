# La sauvegarde : la même image que la base (pg_dump doit avoir la même version que le serveur,
# ou plus récente), et crond, le planificateur de busybox, déjà dans Alpine.
FROM postgres:18-alpine
COPY --chmod=755 sauvegarder.sh /usr/local/bin/sauvegarder
COPY crontab /etc/crontabs/root
# En bonne santé = la dernière sauvegarde a moins de 2 minutes.
HEALTHCHECK --interval=30s --timeout=5s --start-period=90s --retries=2 \
    CMD find /sauvegardes -name '*.sql.gz' -mmin -2 | grep -q .
# crond au premier plan (-f), son journal sur la sortie d'erreur (-d 8) : docker compose logs le montre.
ENTRYPOINT ["crond", "-f", "-d", "8"] 
