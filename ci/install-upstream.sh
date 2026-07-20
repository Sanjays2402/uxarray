#!/usr/bin/env bash
# adapted from https://github.com/pydata/xarray/blob/main/ci/install-upstream-wheels.sh

# forcibly remove packages to avoid artifacts
conda remove -y --force \
    cartopy \
    dask \
    datashader \
    distributed \
    holoviews \
    pandas \
    scikit-learn \
    scipy \
    shapely \
    xarray

pip uninstall -y \
    antimeridian \
    spatialpandas

# conda list
conda list

# if available install from scientific-python nightly wheels
# use stable pandas (not nightly) due to geopandas incompatibility with pandas nightly internals
# (see: https://github.com/UXARRAY/uxarray/issues/1414)
python -m pip install \
    'pandas>=2.0.0'

python -m pip install \
    -i https://pypi.anaconda.org/scientific-python-nightly-wheels/simple \
    --no-deps \
    --pre \
    --upgrade \
    scipy \
    xarray

# scikit-learn nightly install is best-effort, as wheels fail often there. See also:
#    https://github.com/scikit-learn/scikit-learn/issues/32393
#    https://github.com/scikit-learn/scikit-learn/issues/34529
# On failure to install nightly wheel, fall back to latest PyPI release.
if ! python -m pip install \
    -i https://pypi.anaconda.org/scientific-python-nightly-wheels/simple \
    --no-deps \
    --pre \
    --upgrade \
    scikit-learn; \
then
    echo "::warning::scikit-learn nightly wheel unavailable, falling back to latest PyPI release"
    python -m pip install --no-deps --upgrade scikit-learn
fi

# install all remaining packages with --no-deps to avoid dependency conflicts
# (dask/distributed versions may drift, geopandas uses stable release for pandas nightly compatibility)
python -m pip install \
    --no-deps \
    --upgrade \
    git+https://github.com/gadomski/antimeridian.git \
    git+https://github.com/SciTools/cartopy.git \
    git+https://github.com/holoviz/datashader.git \
    git+https://github.com/dask/dask.git \
    git+https://github.com/dask/distributed.git \
    git+https://github.com/holoviz/holoviews.git \
    git+https://github.com/shapely/shapely.git \
    git+https://github.com/holoviz/spatialpandas.git \
    'geopandas>=1.0.0'
