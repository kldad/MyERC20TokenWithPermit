// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.34;

import "./IERC2612.sol";

contract MyERC20Token is IERC2612 {
    address private owner;

    string public override name;
    string public override symbol;
    uint8 public override decimals;
    uint256 private constant BURNING_LIMIT = 10;

    mapping (address owner => uint256 balance) public override balanceOf;
    uint256 public override totalSupply;

    mapping (address owner => mapping (address spender => uint256 remaining)) public override allowance;

    error MyERC20TokenOnlyOwnerMethodCalledByNotOwner(address sender);
    error MyERC20TokenBurningOverLimit(uint256 amount, uint256 limit);
    error MyERC20TokenBurningAllTheBalance(uint256 amount, uint256 balance);
    error MyERC20TokenDeadlineExceeded();
    error MyERC20TokenWrongSigner();

    bytes32 private constant EIP_712_DOMAIN_TYPE_HASH = keccak256(
        "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
    );

    bytes32 private constant PERMIT_TYPE_HASH = keccak256(
        "Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)"
    );

    mapping(address owner => uint256 nonce) public nonces;
    bytes32 public immutable DOMAIN_SEPARATOR;

    modifier onlyOwner {
        if(msg.sender != owner) {
            revert MyERC20TokenOnlyOwnerMethodCalledByNotOwner(msg.sender);
        }    
        _;
    }

    constructor() {
        owner = msg.sender;

        name = "kirillium";
        symbol = "KLD";
        decimals = 2;

        DOMAIN_SEPARATOR = keccak256(
            abi.encode(
                EIP_712_DOMAIN_TYPE_HASH,
                keccak256(bytes(name)),
                keccak256(bytes("1")),
                block.chainid,
                address(this)
            )
        );

        mint(10 * (10 ** decimals));
    }

    function isOwner(address user) public view returns (bool) {
        return user == owner;
    }

    function _transfer(address from, address to, uint256 amount) internal returns (bool success) {
        if(from == address(0)) {
            revert ERC20InvalidSender(from);
        }
        if(to == address(0) || to == from) {
            revert ERC20InvalidReceiver(to);
        }

        uint256 balance = balanceOf[from];
        ///*
        if(amount > balance) {
            revert ERC20InsufficientBalance(from, balance, amount);
        }
        //*/
        //require(amount <= balance, "Insufficient balance");

        unchecked {
            balanceOf[from] -= amount;
        }
        balanceOf[to] += amount;

        emit Transfer(from, to, amount);

        return true;
    }

    function transfer(address to, uint256 amount) public override returns (bool success) {
        return _transfer(msg.sender, to, amount);
    }

    function transferFrom(address from, address to, uint256 amount) public override returns (bool success) {
        if(from == msg.sender) {
            revert ERC20InvalidSender(from);
        }

        uint256 _allowance = allowance[from][msg.sender];
        if(amount > _allowance) {
            revert ERC20InsufficientAllowance(msg.sender, _allowance, amount);
        }

        if( _transfer(from, to, amount) ) {
            unchecked {
                allowance[from][msg.sender] -= amount;
            }
            return true;
        } else 
            return false;
    }

    function approve(address spender, uint256 amount) external override returns (bool) {
        if(msg.sender == address(0)) {
            revert ERC20InvalidApprover(msg.sender);
        }
        if(spender == address(0) || spender == msg.sender) {
            revert ERC20InvalidSpender(spender);
        }

        return _approve(msg.sender, spender, amount);
    }

    function _approve(address _owner, address spender, uint256 amount) public returns (bool success) {
        allowance[_owner][spender] = amount;

        emit Approval(_owner, spender, amount);

        return true;
    }

    function mint(uint256 amount) public onlyOwner {
        balanceOf[msg.sender] += amount;
        totalSupply += amount;
        emit Transfer(address(0), msg.sender, amount);
    }

    function burn(uint256 amount) external onlyOwner {
        uint256 balance = balanceOf[msg.sender];

        if( amount > BURNING_LIMIT ) {
            revert MyERC20TokenBurningOverLimit(amount, BURNING_LIMIT);
        }    

        if( amount >= balance ) {
            revert MyERC20TokenBurningAllTheBalance(amount, balance);
        }    

        unchecked {
            balanceOf[msg.sender] -= amount;
            totalSupply -= amount;
        }    

        emit Transfer(msg.sender, address(0), amount);
    }

    function permit(
        address _owner,
        address spender,
        uint256 value,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        if(deadline < block.timestamp) {
            revert MyERC20TokenDeadlineExceeded();
        }    
        if(_owner == address(0)) {
            revert ERC20InvalidApprover(_owner);
        }
        if(spender == address(0) || spender == _owner) {
            revert ERC20InvalidSpender(spender);
        }

        bytes32 hash = keccak256(
            abi.encodePacked(
                hex"1901",
                DOMAIN_SEPARATOR,
                keccak256(
                    abi.encode(
                        PERMIT_TYPE_HASH,
                        _owner,
                        spender,
                        value,
                        nonces[_owner]++,
                        deadline
                    )
                )
            )
        );

        address signer = ecrecover(hash, v, r, s);
        if(signer != _owner) {
            revert MyERC20TokenWrongSigner();
        }    

        _approve(_owner, spender, value);
    }
}