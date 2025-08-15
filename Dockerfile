ARG build_for=linux/amd64
ARG _DBT_BASE_IMAGE_DISTROLESS
ARG _DBT_BASE_IMAGE_DEBIAN
ARG _DBT_BASE_IMAGE_SHARED
 
FROM ${_DBT_BASE_IMAGE_SHARED} as shared
 
FROM ${_DBT_BASE_IMAGE_DEBIAN} as build
 
#TODO: change your own dbt project path
COPY ./dbt/dbt_example_01/ /app/dbt/ 
ENV https_proxy=http://gateway.bns:8080 
ENV http_proxy=http://gateway.bns:8080

WORKDIR /app/dbt/
RUN sh . /venv/bin/activate \
  && echo $pwd \
  && /venv/bin/dbt clean
 
 
COPY --from=shared /app/artifact_publisher /app/artifact_publisher
COPY --from=shared /app/scripts /app/scripts
COPY --from=shared /app/dbt/shared/ /app/dbt/dbt_packages/shared
COPY --from=shared /app/dbt/shared/dbt_packages/ /app/dbt/dbt_packages
 
ENV https_proxy=
ENV http_proxy=
 
FROM ${_DBT_BASE_IMAGE_DISTROLESS} as final
 
# make sure the tenant name matches line 1 in your profiles.yml
ARG _TENANT
ENV tenant=$_TENANT
 
ARG _SOURCE_TOPIC_ID
ENV _SOURCE_TOPIC_ID=$_SOURCE_TOPIC_ID
 
ARG _TEST_TOPIC_ID
ENV _TEST_TOPIC_ID=$_TEST_TOPIC_ID
 
ARG _GOVERNANCE_PROJECT
ENV _GOVERNANCE_PROJECT=$_GOVERNANCE_PROJECT
 
ARG _METADATA_TOPIC_ID
ENV _METADATA_TOPIC_ID=$_METADATA_TOPIC_ID
 
ARG _PROFILES_DIR_PATH="/app/dbt"
ENV _PROFILES_DIR_PATH=$_PROFILES_DIR_PATH
 
COPY --from=build /app/ /app/
 
RUN ls -l /app/dbt/
WORKDIR /app/dbt/
RUN chmod +x /app/scripts/dbt.sh
#try to test if dbt is found or not
# RUN dbt debug
 
ENTRYPOINT ["/bin/sh", "/app/scripts/dbt.sh"]
