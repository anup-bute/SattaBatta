const Users = artifacts.require("Users");
const IPLGame = artifacts.require("IPLGame");

module.exports = async function (deployer) {
  await deployer.deploy(Users);
  await deployer.deploy(IPLGame);
};
