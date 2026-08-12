import type { Address } from "viem";

const zero = "0x0000000000000000000000000000000000000000" as Address;
const address = (value?: string) => (value?.startsWith("0x") && value.length === 42 ? value : zero) as Address;

export const contracts = {
  desk: address(process.env.NEXT_PUBLIC_DESK_TOKEN),
  nft: address(process.env.NEXT_PUBLIC_DESKFOLK_NFT),
  ownership: address(process.env.NEXT_PUBLIC_BENEFICIAL_OWNER_REGISTRY),
  mandates: address(process.env.NEXT_PUBLIC_MANDATE_REGISTRY),
  amm: address(process.env.NEXT_PUBLIC_DESK_AMM),
  staking: address(process.env.NEXT_PUBLIC_STAKING_VAULT),
  loans: address(process.env.NEXT_PUBLIC_LOAN_VAULT),
};

export const deployed = Object.values(contracts).every((item) => item !== zero);
export const deploymentReady =
  deployed && process.env.NEXT_PUBLIC_DEPLOYMENT_REVISION === "deskamm-r3";

export const erc20Abi = [
  { type: "function", name: "approve", stateMutability: "nonpayable", inputs: [{ name: "spender", type: "address" }, { name: "amount", type: "uint256" }], outputs: [{ type: "bool" }] },
  { type: "function", name: "balanceOf", stateMutability: "view", inputs: [{ name: "account", type: "address" }], outputs: [{ type: "uint256" }] },
] as const;

export const nftAbi = [
  { type: "function", name: "mint", stateMutability: "payable", inputs: [{ name: "quantity", type: "uint256" }], outputs: [] },
  { type: "function", name: "finalizeSeed", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [{ name: "seed", type: "uint256" }] },
  { type: "function", name: "approve", stateMutability: "nonpayable", inputs: [{ name: "to", type: "address" }, { name: "tokenId", type: "uint256" }], outputs: [] },
  { type: "function", name: "ownerOf", stateMutability: "view", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [{ name: "owner", type: "address" }] },
  { type: "function", name: "tokenURI", stateMutability: "view", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [{ name: "uri", type: "string" }] },
] as const;

export const ownershipAbi = [
  { type: "function", name: "beneficialOwner", stateMutability: "view", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [{ name: "owner", type: "address" }] },
  { type: "function", name: "custodianOf", stateMutability: "view", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [{ name: "custodian", type: "address" }] },
] as const;

export const mandateAbi = [
  { type: "function", name: "activate", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }, { name: "mandate", type: "uint8" }], outputs: [] },
  { type: "function", name: "rebalance", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }, { name: "newMandate", type: "uint8" }], outputs: [] },
  { type: "function", name: "claim", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [{ type: "uint256" }] },
] as const;

export const ammAbi = [
  { type: "function", name: "sellNFT", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }, { name: "minOut", type: "uint256" }], outputs: [] },
  { type: "function", name: "buySpecificNFT", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }, { name: "maxIn", type: "uint256" }], outputs: [] },
  { type: "function", name: "isOpen", stateMutability: "view", inputs: [], outputs: [{ type: "bool" }] },
  { type: "function", name: "inventoryLength", stateMutability: "view", inputs: [], outputs: [{ type: "uint256" }] },
] as const;

export const stakingAbi = [
  { type: "function", name: "stake", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [] },
  { type: "function", name: "claim", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [{ type: "uint256" }] },
  { type: "function", name: "startWithdrawal", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [] },
  { type: "function", name: "withdraw", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [] },
] as const;

export const loanAbi = [
  { type: "function", name: "borrow", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }, { name: "duration", type: "uint32" }], outputs: [] },
  { type: "function", name: "repay", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [] },
  { type: "function", name: "liquidate", stateMutability: "nonpayable", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [] },
  { type: "function", name: "interestDue", stateMutability: "view", inputs: [{ name: "tokenId", type: "uint256" }], outputs: [{ name: "amount", type: "uint256" }] },
] as const;
