# Connect4-Haskell
A project that creates a *Connect 4* game by using a **functional programming language** - *Haskell*.

This *Connect 4* game allows player to play against computer that uses **Minimax Game Tree** strategy to decide the next step. 

> [!NOTE]
> Game Rules:
> 1. The game will start with player nought (`O`), which is human player. 
> 2. Computer will be cross (`X`), which always play after human's turn. 
> 3. Human player (`O`) required to perform his turn by entering the column number. 
> 4. Computer will perform its move by game tree logic with **minimax** algorithm. 
> 5. The game will stop and announce the winner after the player or the computer **achieved a line with 4 `O` or `X` vertically, horizontally or diagonally** respectively.

## Compiler Infomation
This game is coded with **Haskell**, alongside with interactive enviroment `GHCi` provided by the *Glasgow Haskell Compiler* `GHC`. 

Install haskell from this [link](https://www.haskell.org/downloads/).

Here my full interpolated haskell code file: [connect4.lhs](./connect4.lhs)

To run the code in `ghc` environment, use `ghci`:
```bash
ghci connect4.lhs
```
> [!WARNING]
> It might take some time for the computer to make a move since it has large search tree and `ghci` is an interpreter. 
> 
> You will need to [compile the file with `ghc` compiler](#compiling-code-file). Or, you can run `runghc` to compile `.hs` or `.lhs` code file without generating `.exe` file:
> ```bash
> runghc connect4.lhs
> ```

### Compiling code file
To compile the code, use this command: 
```bash
ghc connect4.lhs
```

It will generate an "interface file" (`.hi`), an "object file" (`.o`) and an executable file (`.exe`). Click the `.exe` file to run the game, or use command/s below based on your machine (ensure you are in the correct repository):
- in **Windows**, directly run with:
  - in Command Prompt (CMD)
    ```bash
    start connect4.exe # or just the name, connect4.exe
    ```
  - or, in PowerShell: 
    ```bash 
    ./connect4.exe
    ```
- or, in **Linux (Ubuntu/Debian)**, use `Wine`:
  1. Open terminal and use the command below to add the `Wine` repository:
    ```bash
    sudo dpkg --add-architecture i386
    wget -nc https://dl.winehq.org/wine-builds/winehq.key
    sudo apt-key add winehq.key
    sudo add-apt-repository 'deb https://dl.winehq.org/wine-builds/ubuntu/ focal main'  # Replace 'focal' with your Ubuntu version
    ```
  2. Update package list:
    ```bash
    sudo apt update
    ```
  3. Install `Wine`
    ```bash
    sudo apt install --install-recommends winehq-stable
    ```
  4. Run `.exe` using this command:
    ```bash
    wine connect4.exe
    ```
- or, in **macOS**, use `Wine` (but different steps):
  1. Open terminal, install `HomeBrew` (if not already installed):
    ```bash
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    ```
  2. Install `Wine`:
    ```bash
    brew install --cask --no-quarantine wine-stable
    ```
  3. Run `.exe` using this command:
    ```bash
    wine connect4.exe
    ```

---

Ongoing improvements on this project:
- structure the repository into a more readable way
- add testing with `cabal` to ensure accruracy
- adding pipeline for continuous integration
- improve game tree efficiency