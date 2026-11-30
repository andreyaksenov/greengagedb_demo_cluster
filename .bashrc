export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

source /opt/greengagedb/greengage6/greengage_path.sh
export MASTER_DATA_DIRECTORY=/data1/master/gpseg-1
export PGPORT=5432
export PGDATABASE=postgres

export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PXF_HOME=/opt/greengagedb/pxf
export PXF_BASE=$HOME/pxf-base
export PATH=$PXF_HOME/bin:$JAVA_HOME/bin:$PATH
