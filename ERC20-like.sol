// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ERC20_like {

    // 转账事件
    event Transfer(address indexed from, address indexed to, uint256 value);
    // 授权事件
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event Burn(address indexed from, uint256 value);
    event Mint(address indexed from, uint256 value);

    //代币系统
    string private _name;

    string private _symbol;

    // uint256 private _decimals; 默认为18

    uint256 private _totalSupply;

    mapping(address account => uint256) private balances;

    //第三方账户, 用于授权和代扣转账
    mapping(address owner => mapping(address spender => uint256)) private allowances;

    constructor(string memory name_, string memory symbol_) {
        _name = name_;
        _symbol = symbol_;
    }

    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public pure returns (uint256) {
        return 18;
    }

    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view returns (uint256) {
        return balances[account];
    }


    // 创建代币
    function _mint(address account, uint256 amount) external returns (bool) {
        // require(account != address(0), "ERC20: mint to the zero address");
        if (account == address(0)) {
            revert("ERC20: mint to the zero address, because it not have account");
        }
        _totalSupply += amount;
        balances[account] += amount;

        emit Mint(account, amount);
        return true;

    }

    function transfer(address from, address to, uint256 amount) public returns (bool) {
        // require(to != address(0), "ERC20: transfer to the zero address");
        if (from == address(0) || to == address(0)) {
            revert("ERC20: transfer to the zero address, because it not have account");
        }

        if (amount == 0) {
            revert("ERC20: transfer amount must be greater than zero");
        }
        if (balances[from] < amount) {
            revert("ERC20: transfer amount exceeds balance");
        }

        balances[from] -= amount;
        balances[to] += amount;

        // 触发转账事件
        emit Transfer(from, to, amount);

        return true;


    }

    // 消耗燃料、收取手续费、销毁代币等
    function _burn(address account, uint256 amount) external returns (bool) {
        if (account == address(0)) {
            revert("ERC20: burn from the zero address");
        }
        if (balances[account] < amount) {
            revert("ERC20: burn amount exceeds balance");
        }
        
        balances[account] -= amount;
        _totalSupply -= amount;

        emit Burn(account, amount);
        return true;
    }


    // spender授权的地址，一般是合约地址，用于代扣代币
    function approve(address from, address spender, uint256 amount) external returns (bool) { 
        allowances[from][spender] = amount;

        // 触发授权事件
        emit Approval(from, spender, amount);
        return true;
    }

    function transferFrom(address spender, address from, address to, uint256 amount) external returns (bool)  {
        if (allowances[from][spender] < amount) {
            revert("ERC20: transfer amount exceeds allowance");
        }
        allowances[from][spender] -= amount;
        return transfer(from, to, amount); 
    }
     
     //返回剩余的授权额度
    function allowance(address owner, address spender) public view returns (uint256) {
        return allowances[owner][spender];
    }




}