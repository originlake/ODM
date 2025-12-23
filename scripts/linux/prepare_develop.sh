#!/bin/bash

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
source "${SCRIPT_DIR}/base.sh"

installreqs() {
    cd /code
    
    ## Set up library paths
    export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:$RUNPATH/SuperBuild/install/lib

	## Before installing
    echo "Updating the system"
    ensure_prereqs
    check_version
    
    echo "Installing Required Requisites"
    installdepsfromsnapcraft build prereqs
    echo "Installing OpenCV Dependencies"
    installdepsfromsnapcraft build opencv
    echo "Installing OpenSfM Dependencies"
    installdepsfromsnapcraft build opensfm
    echo "Installing OpenMVS Dependencies"
    installdepsfromsnapcraft build openmvs
    
    set -e

    # edt requires numpy to build
    # edt requires numpy to build
    venv/bin/pip install numpy==2.3.2
    venv/bin/pip install -r requirements.txt --ignore-installed
    #if [ ! -z "$GPU_INSTALL" ]; then
    #fi
    set +e
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    installreqs
fi