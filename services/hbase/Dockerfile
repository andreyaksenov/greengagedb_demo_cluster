ARG HBASE_VERSION=2.6.7
FROM eclipse-temurin:11-jre
ARG HBASE_VERSION
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL "https://archive.apache.org/dist/hbase/${HBASE_VERSION}/hbase-${HBASE_VERSION}-hadoop3-bin.tar.gz" \
    | tar xz -C /opt \
 && mv "/opt/hbase-${HBASE_VERSION}-hadoop3" /opt/hbase
ENV HBASE_HOME=/opt/hbase \
    PATH=/opt/hbase/bin:${PATH}
WORKDIR /opt/hbase