#!/bin/bash
set -e
run() {
    # --- ANSI Color/Style Codes ---
    BOLD_GREEN='\033[1;32m'
    BOLD_BLUE='\033[1;34m'
    NC='\033[0m' # No Color (reset)
    
    # Get the current directory, replacing the home path with ~
    CURRENT_DIR=$(pwd | sed "s|^$HOME|~|")
    
    # Construct the bold prompt. The ${NC} resets color/style *before* the '$'.
    PROMPT="${BOLD_GREEN}parallels@debian-gnu-linux-12-6:${BOLD_BLUE}${CURRENT_DIR}${NC}$ "
    
    # Print the prompt, followed by the command (which will be plain)
    echo -e "\n${PROMPT}$@"
    
    # Execute the command
    eval "$@"
}
if ! command -v go &> /dev/null; then
    GO_VERSION="1.21.0"
    OS_NAME=$(uname -s | tr '[:upper:]' '[:lower:]')
    ARCH_NAME=""
    if [ "$(uname -m)" = "x86_64" ]; then
        ARCH_NAME="amd64"
    elif [ "$(uname -m)" = "aarch64" ]; then
        ARCH_NAME="arm64"
    elif [ "$(uname -m)" = "arm64" ]; then
        ARCH_NAME="arm64"
    else
        echo "Unsupported architecture: $(uname -m). Please install Go manually."
        exit 1
    fi
    GO_TAR="go${GO_VERSION}.${OS_NAME}-${ARCH_NAME}.tar.gz"
    GO_URL="https://go.dev/dl/${GO_TAR}"
    run "curl -LO ${GO_URL}"
    run "rm -rf go"
    run "tar -C . -xzf ${GO_TAR}"
    run "rm ${GO_TAR}"
    export PATH=${PWD}/go/bin:$PATH
fi
run 'curl -sSL http://bit.ly/2ysbOFE | bash -s'
run 'cd fabric-samples/test-network'
run './network.sh down'
run 'docker volume prune -f'
run 'docker network prune -f'
run './network.sh up'
run './network.sh createChannel'
run './network.sh deployCC -ccn basic -ccp ../asset-transfer-basic/chaincode-go -ccl go'
run 'export PATH=${PWD}/../bin:$PATH'
run 'export FABRIC_CFG_PATH=$PWD/../config/'
run 'export CORE_PEER_TLS_ENABLED=true'
run 'export CORE_PEER_LOCALMSPID="Org1MSP"'
run 'export CORE_PEER_TLS_ROOTCERT_FILE=${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt'
run 'export CORE_PEER_MSPCONFIGPATH=${PWD}/organizations/peerOrganizations/org1.example.com/users/Admin@org1.example.com/msp'
run 'export CORE_PEER_ADDRESS=localhost:7051'
CMD_INIT='peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem" -C mychannel -n basic --peerAddresses localhost:7051 --tlsRootCertFiles "${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt" --peerAddresses localhost:9051 --tlsRootCertFiles "${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt" -c '\''{"function":"InitLedger","Args":[]}'\'''
run "$CMD_INIT"
sleep 5
CMD_QUERY_ALL='peer chaincode query -C mychannel -n basic -c '\''{"Args":["GetAllAssets"]}'\'''
run "$CMD_QUERY_ALL"
CMD_TRANSFER='peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls --cafile "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem" -C mychannel -n basic --peerAddresses localhost:7051 --tlsRootCertFiles "${PWD}/organizations/peerOrganizations/org1.example.com/peers/peer0.org1.example.com/tls/ca.crt" --peerAddresses localhost:9051 --tlsRootCertFiles "${PWD}/organizations/peerOrganizations/org2.example.com/peers/peer0.org2.example.com/tls/ca.crt" -c '\''{"function":"TransferAsset","Args":["asset6","Christopher"]}'\'''
run "$CMD_TRANSFER"
sleep 5
CMD_QUERY_ONE='peer chaincode query -C mychannel -n basic -c '\''{"Args":["ReadAsset","asset6"]}'\'''
run "$CMD_QUERY_ONE"
run './network.sh down'
run 'docker volume prune -f'
run 'docker network prune -f'
