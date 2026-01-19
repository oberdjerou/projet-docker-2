FROM ubuntu:22.04

RUN apt-get update && apt-get install -y \
    postfix \
    dovecot-core \
    dovecot-imapd \
    dovecot-pop3d \
    postgresql-client \
    mailutils \
    ca-certificates \
    && apt-get clean

# Configuration Postfix
COPY ./config/main.cf /etc/postfix/main.cf
COPY ./config/master.cf /etc/postfix/master.cf

# Configuration Dovecot
COPY ./config/dovecot.conf /etc/dovecot/dovecot.conf
COPY ./config/conf.d /etc/dovecot/conf.d

# Scripts d'initialisation
COPY ./init.sh /init.sh
RUN chmod +x /init.sh

EXPOSE 25 143 587 993

CMD ["/init.sh"]
