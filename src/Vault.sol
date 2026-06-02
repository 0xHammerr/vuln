// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract Vault {
    address public owner;
    mapping(address => uint256) public balances;

    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed owner, address indexed to, uint256 amount);
    event Initialized(address indexed oldOwner, address indexed newOwner);

    function initialize(address _owner) public {
        address oldOwner = owner;
        owner = _owner;
        emit Initialized(oldOwner, _owner);
    }

    function deposit() public payable {
        require(msg.value > 0, "Vault: zero deposit");
        balances[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    function withdraw(address _to, uint256 _amount) public {
        require(msg.sender == owner, "Vault: only owner");
        uint256 vaultBalance = address(this).balance;
        require(_amount <= vaultBalance, "Vault: insufficient balance");
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Vault: transfer failed");
        emit Withdrawn(msg.sender, _to, _amount);
    }

    function totalBalance() public view returns (uint256) {
        return address(this).balance;
    }

    receive() external payable {
        balances[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }
}
