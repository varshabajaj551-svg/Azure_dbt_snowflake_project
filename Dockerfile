# Use an official Python runtime as a parent image
FROM python:3.11-slim-bookworm

# Update OS packages and install git (required for some dbt dependencies/packages)
RUN apt-get update -y && \
    apt-get install -y git && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Set the working directory in the container
WORKDIR /usr/app

# Install dbt-snowflake (version matched to your environment 1.11.x)
RUN pip install --no-cache-dir dbt-snowflake~=1.11.0

# Copy your dbt project files over to the docker image
# This assumes the Dockerfile is placed inside aws_dbt_snowflake_project/
COPY . .

# Copy the entrypoint script
COPY entrypoint.sh .
RUN chmod +x entrypoint.sh

# The default command to run when the container starts
ENTRYPOINT ["./entrypoint.sh"]
