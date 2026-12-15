#!/usr/bin/env bash
set -euo pipefail

SCRIPTDIR=$(dirname "$0")

CONFIG_SERVER_REPO=https://github.com/sdcio/config-server.git
CHART_SDC="$SCRIPTDIR/charts/sdc"
CHART_CRDS="$SCRIPTDIR/charts/sdc-crds"

echo "Updating CRDs from ${CONFIG_SERVER_REPO} using app version from ${CHART_SDC}/values.yaml"

tmpdir=$(mktemp -d)

git clone "${CONFIG_SERVER_REPO}" $tmpdir >/dev/null 2>&1

APP_VERSION=$( yq -r '.controller.image.tag' ${CHART_SDC}/values.yaml )
if [ -z "$APP_VERSION" ] || [ "$APP_VERSION" = "null" ]; then \
    echo "ERROR: could not read controller.image.tag from ${CHART_SDC}/values.yaml" >&2; exit 1
fi

pushd $tmpdir >/dev/null

git fetch --all --tags >/dev/null 2>&1 || true
git checkout "$APP_VERSION" >/dev/null 2>&1 || true

mkdir -p ${CHART_SDC}/crds ${CHART_CRDS}/templates

rm -f ${CHART_SDC}/crds/inv.sdcio.* ${CHART_CRDS}/templates/inv.sdcio.*

cp artifacts/inv.sdcio.* ${CHART_SDC}/crds/
cp artifacts/inv.sdcio.* ${CHART_CRDS}/templates/

echo "CRDs updated in ${CHART_SDC}/crds and ${CHART_CRDS}/templates"

popd >/dev/null

rm -rf "$tmpdir"
