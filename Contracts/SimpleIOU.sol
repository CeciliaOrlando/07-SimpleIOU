// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SimpleIOU {
    mapping(address => mapping(address => uint256)) private debts;
    mapping(address => uint256) private balances;

    event DebtRecorded(address indexed debtor, address indexed creditor, uint256 amount);
    event DebtSettled(address indexed debtor, address indexed creditor, uint256 amountPaid);
    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);

    function deposit() public payable {
        balances[msg.sender] += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw(uint256 _amount) public {
        require(balances[msg.sender] >= _amount, "IOU: Insufficient balance for withdrawal.");
        
        balances[msg.sender] -= _amount;

        (bool success, ) = payable(msg.sender).call{value: _amount}("");
        require(success, "IOU: Ether transfer failed.");

        emit Withdrawal(msg.sender, _amount);
    }
    
    function recordDebt(address _creditor, uint256 _amount) public {
        require(_amount > 0, "IOU: Amount must be greater than zero.");
        require(_creditor != msg.sender, "IOU: Cannot owe yourself.");

        debts[_creditor][msg.sender] += _amount;

        emit DebtRecorded(msg.sender, _creditor, _amount);
    }
    
    function settleDebt(address _creditor, uint256 _amount) public {
        uint256 pendingDebt = debts[_creditor][msg.sender];
        require(_amount > 0, "IOU: Amount must be greater than zero.");
        require(pendingDebt >= _amount, "IOU: Payment exceeds pending debt.");
        require(balances[msg.sender] >= _amount, "IOU: Insufficient balance in contract.");

        balances[msg.sender] -= _amount; 
        balances[_creditor] += _amount; 
        debts[_creditor][msg.sender] -= _amount; 

        emit DebtSettled(msg.sender, _creditor, _amount);
    }
    
    function getDebt(address _debtor, address _creditor) public view returns (uint256) {
        return debts[_creditor][_debtor];
    }
    
    function getBalance() public view returns (uint256) {
        return balances[msg.sender];
    }
}