pragma solidity ^0.5.16;

import "./Mortal.sol";

contract IPLGame is Mortal {

    // State variables
    uint public currentGame = 1;
    uint public minimumAmount = 1 finney;

    // Mappings
    mapping(uint => mapping(string => address payable[])) predictions;
    mapping(uint => mapping(address => uint)) public betAmount;
    mapping(uint => string) public result;

    // Events
    event Winner(uint indexed matchId, address indexed winner, uint amount);
    event BetPlaced(address indexed bettor, uint indexed matchId, string team, uint amount);
    event ResultSet(uint indexed matchId, string winningTeamId, string losingTeamId);
    event Winners(uint indexed matchId, address payable[] winners);
    event Losers(uint indexed matchId, address payable[] losers);

    // Place a bet
    function makeBet(uint _matchId, string memory _team, uint _timestamp) public payable {
        require((_timestamp < now), "Can't place bet after allowed time.");
        require((msg.value >= minimumAmount), "Minimum bet of 1 finney can be placed.");
        require(betAmount[_matchId][msg.sender] == 0, "Already placed a bet before");

        predictions[_matchId][_team].push(msg.sender);
        betAmount[_matchId][msg.sender] = msg.value;

        emit BetPlaced(msg.sender, _matchId, _team, msg.value);
    }

    function getPredictions(uint _matchId, string memory _team) public view returns (address payable[] memory) {
        return predictions[_matchId][_team];
    }

    function getPredictionNumber(uint _matchId, string memory _team) public view returns (uint) {
        return predictions[_matchId][_team].length;
    }

    // Set match result & distribute rewards
    function setResult(uint _matchId, string memory _winningTeamId, string memory _losingTeamId) public onlyOwner {
        require((_matchId == currentGame), "Only set the results for current game");

        emit ResultSet(_matchId, _winningTeamId, _losingTeamId);
        result[_matchId] = _winningTeamId;

        // Collect losers
        address payable[] memory losers = predictions[_matchId][_losingTeamId];
        emit Losers(_matchId, losers);

        uint toDistribute = 0;
        uint total = 0;

        // Sum loser bets
        for (uint i = 0; i < losers.length; i++) {
            toDistribute += betAmount[_matchId][losers[i]];
        }

        // House takes 10% cut
        toDistribute = (toDistribute / 10) * 9;

        // Collect winners
        address payable[] memory winners = predictions[_matchId][_winningTeamId];
        emit Winners(_matchId, winners);

        // Calculate total winner bet pool
        for (uint i = 0; i < winners.length; i++) {
            total += betAmount[_matchId][winners[i]];
        }

        // Distribute winnings
        for (uint i = 0; i < winners.length; i++) {
            uint transferAmount = (toDistribute * betAmount[_matchId][winners[i]]) / total;
            winners[i].transfer(transferAmount);

            emit Winner(_matchId, winners[i], transferAmount - betAmount[_matchId][winners[i]]);
        }

        currentGame++;
    }

    function getResult(uint _matchId) public view returns (string memory) {
        return result[_matchId];
    }

    function playerBalance() public view returns (uint) {
        return msg.sender.balance / (1 finney);
    }

    function getCurrentGame() public view returns (uint) {
        return currentGame;
    }
}
