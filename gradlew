#!/bin/sh
# Gradle Wrapper launcher (compacto). Requer gradle/wrapper/gradle-wrapper.jar.
# Se o .jar nao estiver no repositorio, o workflow do GitHub Actions o gera automaticamente.
app_path=$0
while [ -h "$app_path" ]; do
    ls=$(ls -ld "$app_path")
    link=${ls#*' -> '}
    case $link in
        /*) app_path=$link ;;
        *) app_path=$(dirname "$app_path")/$link ;;
    esac
done
APP_HOME=$(cd "$(dirname "$app_path")" > /dev/null && pwd -P) || exit

if [ -n "$JAVA_HOME" ] && [ -x "$JAVA_HOME/bin/java" ]; then
    JAVACMD=$JAVA_HOME/bin/java
else
    JAVACMD=java
    command -v java > /dev/null 2>&1 || { echo "ERRO: Java nao encontrado. Instale o JDK 17." >&2; exit 1; }
fi

WRAPPER_JAR=$APP_HOME/gradle/wrapper/gradle-wrapper.jar
if [ ! -f "$WRAPPER_JAR" ]; then
    echo "ERRO: $WRAPPER_JAR nao encontrado. Rode 'gradle wrapper --gradle-version 8.5' uma vez ou use o workflow do GitHub." >&2
    exit 1
fi

exec "$JAVACMD" -Xmx64m -Xms64m -Dorg.gradle.appname=gradlew \
    -classpath "$WRAPPER_JAR" org.gradle.wrapper.GradleWrapperMain "$@"
