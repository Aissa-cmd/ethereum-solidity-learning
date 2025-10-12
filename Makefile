-include .env

.PHONY: format build clean remove install update deploy-sepolia

format:; forge fmt

build:; forge build

# Clean the repo
clean  :; forge clean

# Remove modules
remove :; rm -rf .gitmodules && rm -rf .git/modules/* && rm -rf lib && touch .gitmodules && git add . && git commit -m "modules"

install :; forge install cyfrin/foundry-devops@0.2.2 && forge install smartcontractkit/chainlink-brownie-contracts@1.1.1 && forge install foundry-rs/forge-std@v1.8.2

# Update Dependencies
update:; forge update

deploy-sepolia:
	forge script ./script/FundMe.s.sol:FundMeScript --rpc-url $(SEPOLIA_TESTNET) --account sepolia1 --verify --etherscan-api-key $(ETHERSCAN_API_KEY) --broadcast
