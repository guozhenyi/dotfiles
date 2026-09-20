@echo off

rem cd /d ruoyi-admin
rem mvn spring-boot:run

mvn install -DskipTests -pl ruoyi-admin -am && mvn spring-boot:run -pl ruoyi-admin
