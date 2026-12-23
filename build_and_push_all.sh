#!/bin/sh
#
# Copyright © 2016-2026 The Thingsboard Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

set -e # exit on any error

# Fetch the current branch name and latest commit ID
BRANCH_NAME=$(git rev-parse --abbrev-ref HEAD | sed 's/[\/]/-/g')
COMMIT_ID=$(git rev-parse --short HEAD)

# Combine them to create a version tag
VERSION_TAG="${BRANCH_NAME}-${COMMIT_ID}"

echo "$(date) Building project from $VERSION_TAG ..."
set -x

# Performing the same steps as described in README.md
docker buildx prune -af
mvn clean install -P push-docker-amd-arm-images -pl base -Ddebian.codename=trixie-slim
# Base image build below will use default Debian codename (from pom.xml's)
mvn clean install -P push-docker-amd-arm-images -pl base
mvn clean install -P push-docker-amd-arm-images -pl '!base,!openjdk11,!connectivity/coap'
# Node.js 22 on bookworm: remove once all supported ThingsBoard lines use Node.js 24
mvn clean install -P push-docker-amd-arm-images -pl node -Dnode.version=22.23.5 -Ddebian.codename=bookworm-slim -Ddocker.platform=linux/amd64,linux/arm64,linux/arm/v7 -Ddocker.push-arm-amd-image.phase=none

set +x
echo "$(date) Done. ${VERSION_TAG}"
