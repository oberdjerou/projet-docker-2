FROM asterisk:latest

RUN apt-get update && apt-get install -y \
    asterisk-modules \
    asterisk-config \
    && apt-get clean

COPY ./config/extensions.conf /etc/asterisk/extensions.conf
COPY ./config/sip.conf /etc/asterisk/sip.conf
COPY ./config/voicemail.conf /etc/asterisk/voicemail.conf

EXPOSE 5060 5061 8088 10000-10100

CMD ["asterisk", "-f"]
