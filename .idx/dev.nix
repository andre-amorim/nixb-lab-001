# To learn more about how to use Nix to configure your environment
# see: https://developers.google.com/idx/guides/customize-idx-env
{ pkgs, ... }: {
  # Which nixpkgs channel to use.
  channel = "stable-24.05"; # [cite: 2]

  # Use https://search.nixos.org/packages to find packages
  packages = [
    pkgs.bitcoin    # Bitcoin node (bitcoind, bitcoin-cli)
    pkgs.clightning # Core Lightning node (lightningd, lightning-cli)
    pkgs.python311  # We will need Python for LNbits
  ];

  # Sets environment variables in the workspace 
  env = {
    # Define data directories for our regtest lab
    # Using /tmp/ makes them non-persistent, which is good for a lab.
    BITCOIN_DATA_DIR = "/tmp/bitcoin-regtest";
    CLN_DATA_DIR = "/tmp/cln-regtest";
  };

  idx = {
    # Search for the extensions you want on https://open-vsx.org/ and use "publisher.id"
    extensions = [
      "google.gemini-cli-vscode-ide-companion" # [cite: 4]
      "ms-python.python"                       # For LNbits development
    ];

    # Enable previews
    previews = {
      enable = true; # [cite: 5]
      previews = {};
    };

    # Workspace lifecycle hooks
    workspace = {
      # Runs when a workspace is first created
      onCreate = {
        # Open these files by default
        default.openFiles = [ ".idx/dev.nix" "README.md" ]; # [cite: 9]
      };

      # Runs when the workspace is (re)started 
      onStart = {
        # This script starts our Bitcoin and Lightning nodes in the background
        start-lab = ''
          echo "Starting regtest lab..."
          echo "Bitcoin data: $BITCOIN_DATA_DIR"
          echo "C-Lightning data: $CLN_DATA_DIR"
          
          # Start bitcoind in regtest mode, as a daemon
          bitcoind -regtest -datadir=$BITCOIN_DATA_DIR -daemon
          
          echo "Waiting 3s for bitcoind to initialize..."
          sleep 3
          
          # Start lightningd in regtest mode, pointing to our bitcoind
          # It finds the RPC cookie in $BITCOIN_DATA_DIR
          lightningd --network=regtest --lightning-dir=$CLN_DATA_DIR --bitcoin-datadir=$BITCOIN_DATA_DIR --daemon
          
          echo "🚀 Regtest lab services are starting!"
          echo "It may take ~10-15s for them to be fully ready."
          echo "-----------------------------------------------------"
        '';
      };
    };
  };
}