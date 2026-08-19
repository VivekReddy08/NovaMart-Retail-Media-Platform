FROM google/cloud-sdk:slim

WORKDIR /app

COPY sql ./sql
COPY scripts ./scripts
COPY tests ./tests

RUN chmod +x scripts/run_pipeline.sh \
    && chmod +x scripts/run_data_quality.sh

CMD ["bash", "scripts/run_pipeline.sh"]
