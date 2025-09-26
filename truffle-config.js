module.exports = {
  networks: {
    development: {
      host: "127.0.0.1",
      port: 8545,       // Ganache port
      network_id: "*"
    }
  },
  compilers: {
    solc: {
      version: "0.5.16",
      settings: {
        optimizer: { enabled: true, runs: 200 }
      }
    }
  }
};
