// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract MonthlyBilling {
    struct Customer {
        uint serviceId;
        uint balance;
        uint lastBilledMonth;
    }

    mapping(uint => Customer) public customers;
    uint public billAmount = 1000;
    uint public minimumBalance = 500;

    event BillGenerated(uint customerId, uint amount, uint month);
    event PaymentDeducted(uint customerId, uint amount);
    event LowBalance(uint customerId, uint balance);

    function registerCustomer(uint customerId, uint serviceId, uint initialBalance) public {
        customers[customerId] = Customer(serviceId, initialBalance, 0);
    }

    function generateAndDeductBill(uint customerId) public {
        Customer storage customer = customers[customerId];
        require(customer.serviceId != 0, "Customer not registered");

        (uint year, uint month) = _getYearMonth(block.timestamp);
        uint currentMonth = year * 12 + month;

        require(customer.lastBilledMonth < currentMonth, "Already billed this month");

        emit BillGenerated(customerId, billAmount, currentMonth);

        if(customer.balance >= billAmount) {
            customer.balance -= billAmount;
            emit PaymentDeducted(customerId, billAmount);
        } else {
            emit LowBalance(customerId, customer.balance);
        }

        customer.lastBilledMonth = currentMonth;
    }

    function _getYearMonth(uint timestamp) internal pure returns (uint year, uint month) {
        uint z = timestamp / 86400 + 719468;
        uint era = (z >= 0 ? z : z - 146096) / 146097;
        uint doe = z - era * 146097;
        uint yoe = (doe - doe/1460 + doe/36524 - doe/146096) / 365;
        year = yoe + era * 400;
        uint doy = doe - (365*yoe + yoe/4 - yoe/100);
        uint mp = (5*doy + 2)/153;

        if (mp < 10) {
            month = mp + 3;
        } else {
            month = mp - 9;
        }

        year = year + (month <= 2 ? 1 : 0);
    }

    function getBalance(uint customerId) public view returns (uint) {
        return customers[customerId].balance;
    }
}
