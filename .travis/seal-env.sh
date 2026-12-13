# Sourced from .travis.yml before_install (exports persist into later phases).
# Travis no longer provisions openjdk7, so the SEAL_JDK=7 leg runs on a Zulu 7
# tarball; Maven 3.8.8 is installed on every leg because the image's Maven 3.9.x
# cannot run on JDK 7.
set -e

if [ "$SEAL_JDK" = "7" ]; then
  ZULU=zulu7.56.0.11-ca-jdk7.0.352-linux_x64
  BASE_CACERTS="$(find -L "$JAVA_HOME" -name cacerts | head -n 1)"
  mkdir -p /tmp/zulu-jdk
  curl -fsSL "https://cdn.azul.com/zulu/bin/${ZULU}.tar.gz" | tar -xz --strip-components=1 -C /tmp/zulu-jdk
  # JDK 7's bundled CA store is too old for Maven Central's certificate chain.
  cp "$BASE_CACERTS" /tmp/zulu-jdk/jre/lib/security/cacerts
  export JAVA_HOME=/tmp/zulu-jdk
  export PATH="$JAVA_HOME/bin:$PATH"
  export MAVEN_OPTS="-Dhttps.protocols=TLSv1.2 -XX:MaxPermSize=512m"
fi

MVN_VERSION=3.8.8
curl -fsSL "https://archive.apache.org/dist/maven/maven-3/${MVN_VERSION}/binaries/apache-maven-${MVN_VERSION}-bin.tar.gz" | tar -xz -C /tmp
export M2_HOME=/tmp/apache-maven-${MVN_VERSION}
export PATH="$M2_HOME/bin:$PATH"

set +e
java -version
mvn -version
