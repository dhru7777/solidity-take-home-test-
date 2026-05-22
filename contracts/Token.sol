pragma solidity 0.7.0;

import "./IERC20.sol";
import "./IMintableToken.sol";
import "./IDividends.sol";
import "./SafeMath.sol";

contract Token is IERC20, IMintableToken, IDividends { // This IS A CONTRACT DECALRATION: cONTRACT PROMISES THESE INTERFACES WILL BE IMPLEMENTED
  // ------------------------------------------ //
  // ----- BEGIN: DO NOT EDIT THIS SECTION ---- //
  // ------------------------------------------ //
  using SafeMath for uint256;
  uint256 public totalSupply;
  uint256 public decimals = 18;
  string public name = "Test token";  //These are the core facts of the token: Reduces arithmetic Mistakes , needed for proportional shares
  string public symbol = "TEST";       // Readibility
  mapping (address => uint256) public balanceOf;
  // ------------------------------------------ //
  // ----- END: DO NOT EDIT THIS SECTION ------ //  
  // ------------------------------------------ //
// these are the state variables
  // IERC20
  mapping(address => mapping(address => uint256)) private _allowances; // Permission slips(approve + transferFrom)

  // IDividends
  address[] private _holders; // list of token holders
  mapping(address => bool) private _isHolder; // boolean to check if an address is a holder
  mapping(address => uint256) private _holderIndex; // location

  mapping(address => uint256) private _withdrawableDividend;// Unclaimed divedent balance

    function _addHolder(address addr) private {
    if (!_isHolder[addr] && balanceOf[addr] > 0) {
      _holderIndex[addr] = _holders.length;  // These are the helper functions,run when balance changes
      _holders.push(addr);
      _isHolder[addr] = true;
    }
  }

  function _removeHolder(address addr) private {
    if (_isHolder[addr] && balanceOf[addr] == 0) {
      uint256 idx = _holderIndex[addr];
      address last = _holders[_holders.length - 1];
      _holders[idx] = last;                                 // This is the logic for removing a holder Swap and pop
      _holderIndex[last] = idx;
      _holders.pop();
      delete _isHolder[addr];
      delete _holderIndex[addr];
    }
  }
  function allowance(address owner, address spender) external view override returns (uint256) {   // How much spender is allowed to spend on behalf of owner
    return _allowances[owner][spender];    
  }
  function transfer(address to, uint256 value) external override returns (bool) { //You send tokens to the friend 
    require(balanceOf[msg.sender] >= value, "insufficient balance");
    balanceOf[msg.sender] = balanceOf[msg.sender].sub(value);
    balanceOf[to] = balanceOf[to].add(value);
    if (value > 0) {
      _removeHolder(msg.sender);
      _addHolder(to);
    }
    return true;
  }
  function approve(address spender, uint256 value) external override returns (bool) { // you allow the friend to spend a certain amount 
    _allowances[msg.sender][spender] = value;
    return true;
  }
  function transferFrom(address from, address to, uint256 value) external override returns (bool) {
    require(_allowances[from][msg.sender] >= value, "insufficient allowance");   // check if the friend has allowed the spender to spend the amount
    require(balanceOf[from] >= value, "insufficient balance");
    _allowances[from][msg.sender] = _allowances[from][msg.sender].sub(value);
    balanceOf[from] = balanceOf[from].sub(value);
    balanceOf[to] = balanceOf[to].add(value);
    if (value > 0) {
      _removeHolder(from);
      _addHolder(to);
    }
    return true;
  }
  // ─── IMintableToken ──────────────────────────────────────────────── // helps in maintaining the accounting change- Balance up
  //Total supply up, holder added or not
  function mint() external payable override {
    require(msg.value > 0, "must send ETH");     
    balanceOf[msg.sender] = balanceOf[msg.sender].add(msg.value);
    totalSupply = totalSupply.add(msg.value);
    _addHolder(msg.sender);
  }
  function burn(address payable dest) external override {   // Destroy the tokens and recieves ETH back  , accounting change for balance is 0, supply down,
  // holder removed or not
    uint256 amount = balanceOf[msg.sender];           
    require(amount > 0, "nothing to burn");
    balanceOf[msg.sender] = 0;
    totalSupply = totalSupply.sub(amount);
    _removeHolder(msg.sender);
    dest.transfer(amount);
  }
  // ─── IDividends ──────────────────────────────────────────────────────────────
  function getNumTokenHolders() external view override returns (uint256) {
    return _holders.length;
  }
  function getTokenHolder(uint256 index) external view override returns (address) {
    if (index == 0 || index > _holders.length) return address(0);
    return _holders[index - 1];
  }
  function recordDividend() external payable override {  // SPLTS THE ETH AMONG HOLDERS PROPORTIONALLY
    require(msg.value > 0, "must send ETH");
    require(totalSupply > 0, "no holders");
    for (uint256 i = 0; i < _holders.length; i++) {
      address holder = _holders[i];
      uint256 share = msg.value.mul(balanceOf[holder]).div(totalSupply);
      _withdrawableDividend[holder] = _withdrawableDividend[holder].add(share);
    }
  }
  function getWithdrawableDividend(address payee) external view override returns (uint256) {
    return _withdrawableDividend[payee];  // Shows a claimable ETH amount for the payee
  }
  function withdrawDividend(address payable dest) external override {
    uint256 amount = _withdrawableDividend[msg.sender];// Pays out saved dividends balance
    require(amount > 0, "nothing to withdraw");
    _withdrawableDividend[msg.sender] = 0;
    dest.transfer(amount); // destroyed
  }
}
