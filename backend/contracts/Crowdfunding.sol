// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Crowdfunding {
    struct Campaign {
        address payable owner;
        uint256 goal;
        uint256 deadline;
        uint256 raisedAmount;
        bool withdrawn;
        mapping(address => uint256) contributions;
    }

    uint256 public campaignCount;
    mapping(uint256 => Campaign) private campaigns;

    event CampaignCreated(uint256 indexed id, address owner, uint256 goal, uint256 deadline);
    event Contributed(uint256 indexed id, address contributor, uint256 amount);
    event Refunded(uint256 indexed id, address contributor, uint256 amount);
    event Withdrawn(uint256 indexed id, uint256 amount);

    modifier campaignExists(uint256 _id) {
        require(_id > 0 && _id <= campaignCount, "Campaign does not exist");
        _;
    }

    function createCampaign(uint256 _goal, uint256 _durationInSeconds) external {
        require(_goal > 0, "Goal must be greater than 0");
        require(_durationInSeconds > 0, "Duration must be greater than 0");

        campaignCount++;
        Campaign storage c = campaigns[campaignCount];
        c.owner = payable(msg.sender);
        c.goal = _goal;
        c.deadline = block.timestamp + _durationInSeconds;

        emit CampaignCreated(campaignCount, msg.sender, _goal, c.deadline);
    }

    function contribute(uint256 _id) external payable campaignExists(_id) {
        Campaign storage c = campaigns[_id];
        require(block.timestamp < c.deadline, "Campaign ended");
        require(msg.value > 0, "Contribution must be > 0");

        c.contributions[msg.sender] += msg.value;
        c.raisedAmount += msg.value;

        emit Contributed(_id, msg.sender, msg.value);
    }

    function refund(uint256 _id) external campaignExists(_id) {
        Campaign storage c = campaigns[_id];
        require(block.timestamp > c.deadline, "Campaign still active");
        require(c.raisedAmount < c.goal, "Goal reached, no refunds");

        uint256 contributed = c.contributions[msg.sender];
        require(contributed > 0, "No contribution found");

        c.contributions[msg.sender] = 0;
        payable(msg.sender).transfer(contributed);

        emit Refunded(_id, msg.sender, contributed);
    }

    function withdraw(uint256 _id) external campaignExists(_id) {
        Campaign storage c = campaigns[_id];
        require(msg.sender == c.owner, "Only owner can withdraw");
        require(block.timestamp > c.deadline, "Campaign not ended");
        require(c.raisedAmount >= c.goal, "Goal not reached");
        require(!c.withdrawn, "Already withdrawn");

        c.withdrawn = true;
        c.owner.transfer(c.raisedAmount);

        emit Withdrawn(_id, c.raisedAmount);
    }

    function getCampaign(uint256 _id)
        external
        view
        campaignExists(_id)
        returns (address owner, uint256 goal, uint256 deadline, uint256 raisedAmount, bool withdrawn)
    {
        Campaign storage c = campaigns[_id];
        return (c.owner, c.goal, c.deadline, c.raisedAmount, c.withdrawn);
    }

    function getContribution(uint256 _id, address _user)
        external
        view
        campaignExists(_id)
        returns (uint256)
    {
        return campaigns[_id].contributions[_user];
    }
}
