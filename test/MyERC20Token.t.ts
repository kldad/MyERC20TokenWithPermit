// test/MyERC20Token.t.ts
import assert from "node:assert/strict";
import { describe, it, before } from "node:test";

import { network } from "hardhat";

describe("MyERC20Token (ERC-2612) — permit only", async function () {
  const { viem } = await network.create();
  const publicClient = await viem.getPublicClient();

  const walletClients = await viem.getWalletClients();
  const [owner, spender] = walletClients;

  let tokenAddress: `0x${string}`;
  let tokenContract: any;

  const TOKEN_NAME = "kirillium";
  const TOKEN_VERSION = "1";

  before(async () => {
    const contract = await viem.deployContract("MyERC20Token");
    tokenAddress = contract.address;
    tokenContract = await viem.getContractAt("MyERC20Token", tokenAddress);
  });

  describe("permit()", () => {
    it("should approve via EIP-712 signature", async function () {
      const chainId = publicClient.chain.id;

      const nonce = await tokenContract.read.nonces([owner.account.address]);

      const domain = {
        name: TOKEN_NAME,
        version: TOKEN_VERSION,
        chainId,
        verifyingContract: tokenAddress,
      };

      const types = {
        Permit: [
          { name: "owner", type: "address" },
          { name: "spender", type: "address" },
          { name: "value", type: "uint256" },
          { name: "nonce", type: "uint256" },
          { name: "deadline", type: "uint256" },
        ],
      };

      const value = 500n;
      const deadline = BigInt(Math.floor(Date.now() / 1000)) + 24n * 60n * 60n;

      const message = {
        owner: owner.account.address,
        spender: spender.account.address,
        value,
        nonce,
        deadline,
      };

      const signature = await owner.signTypedData({
        domain,
        types,
        message,
        primaryType: "Permit",
      });

      const v = parseInt(signature.slice(130, 132), 16);
      const r = `0x${signature.slice(2, 66)}`;
      const s = `0x${signature.slice(66, 130)}`;

      await tokenContract.write.permit([
        owner.account.address,
        spender.account.address,
        value,
        BigInt(deadline),
        v,
        r,
        s,
      ]);

      const allowance = await tokenContract.read.allowance([
        owner.account.address,
        spender.account.address,
      ]);
      assert.equal(Number(allowance), Number(value));

      const newNonce = await tokenContract.read.nonces([owner.account.address]);
      assert.equal(Number(newNonce), Number(nonce + 1n));
    });

    it("should revert if nonce mismatch", async function () {
      const chainId = publicClient.chain.id;
      const nonce = 12345n;
      const value = 300n;
      const deadline = BigInt(Math.floor(Date.now() / 1000)) + 24n * 60n * 60n;

      const domain = {
        name: TOKEN_NAME,
        version: TOKEN_VERSION,
        chainId,
        verifyingContract: tokenAddress,
      };

      const message = {
        owner: owner.account.address,
        spender: spender.account.address,
        value,
        nonce,
        deadline,
      };

      const signature = await owner.signTypedData({
        domain,
        types: {
          Permit: [
            { name: "owner", type: "address" },
            { name: "spender", type: "address" },
            { name: "value", type: "uint256" },
            { name: "nonce", type: "uint256" },
            { name: "deadline", type: "uint256" },
          ],
        },
        message,
        primaryType: "Permit",
      });

      const v = parseInt(signature.slice(130, 132), 16);
      const r = `0x${signature.slice(2, 66)}`;
      const s = `0x${signature.slice(66, 130)}`;

      try {
        await tokenContract.write.permit([
          owner.account.address,
          spender.account.address,
          value,
          BigInt(deadline),
          v,
          r,
          s,
        ]);
        assert.fail("Should have reverted with MyERC20TokenWrongSigner");
      } catch (e: any) {
        assert.ok(e.message.includes("MyERC20TokenWrongSigner"));
      }
    });

    it("should revert if deadline passed", async function () {
      const block = await publicClient.getBlock();
      const currentTimestamp = block.timestamp as bigint;
      const chainId = publicClient.chain.id;
      const nonce = 0n;
      const value = 200n;
      const pastDeadline = currentTimestamp - 1n; // прошла 1 секунда

      const domain = {
        name: TOKEN_NAME,
        version: TOKEN_VERSION,
        chainId,
        verifyingContract: tokenAddress,
      };

      const message = {
        owner: owner.account.address,
        spender: spender.account.address,
        value,
        nonce,
        deadline: pastDeadline,
      };

      const signature = await owner.signTypedData({
        domain,
        types: {
          Permit: [
            { name: "owner", type: "address" },
            { name: "spender", type: "address" },
            { name: "value", type: "uint256" },
            { name: "nonce", type: "uint256" },
            { name: "deadline", type: "uint256" },
          ],
        },
        message,
        primaryType: "Permit",
      });

      const v = parseInt(signature.slice(130, 132), 16);
      const r = `0x${signature.slice(2, 66)}`;
      const s = `0x${signature.slice(66, 130)}`;

      try {
        await tokenContract.write.permit([
          owner.account.address,
          spender.account.address,
          value,
          pastDeadline,
          v,
          r,
          s,
        ]);
        assert.fail("Should have reverted with MyERC20TokenDeadlineExceeded");
      } catch (e: any) {
        assert.ok(e.message.includes("MyERC20TokenDeadlineExceeded"));
      }
    });
  });
});