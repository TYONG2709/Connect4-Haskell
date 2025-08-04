Connect Four Game

----------------------------------------------------------------------

Library file
------------

> import Data.List ( transpose )
> import Data.Char ( toUpper )
> import Data.Ix ( inRange )
> import Text.Read ( readMaybe )
> import System.IO.Unsafe ( unsafePerformIO )
> import System.Random ( randomRIO ) 
  
----------------------------------------------------------------------

Structure of the game tree
---------------------------

> rows :: Int
> rows = 6
>
> cols :: Int
> cols = 7
>
> win :: Int
> win = 4 -- condition to win
>
> depth :: Int
> depth = 6

The board itself is represented as a list of rows, where each row is
a list of player values, subject to the above row and column sizes:

> type Board = [Row]
>
> type Row = [Player]

A player value is either a nought, a blank, or a cross, with a blank
representing a position on the board that is not yet occupied:

> data Player = O | B | X
>               deriving (Ord, Eq, Show)

Board examples:

- a board with more noughts (O)

> test1 :: Board
> test1 = [[B,B,B,B,B,B,B],
>          [B,B,B,B,B,B,B],
>          [B,B,B,B,B,B,B],
>          [B,B,B,X,X,B,B],
>          [B,B,O,O,X,B,B],
>          [B,O,O,X,O,X,O]]

- a board with same number of noughts and crosses (X)

> test2 :: Board
> test2 = [[B,B,B,B,B,B,B],
>          [B,B,B,B,B,B,B],
>          [B,B,B,B,B,B,B],
>          [B,B,B,X,X,B,B],
>          [B,O,O,O,X,B,B],
>          [B,O,O,X,X,X,O]]

- a blank board (with all B, at the beginning of the game)

> initial :: Board
> initial = replicate rows (replicate cols B)

The following code displays a board on the screen:

> showBoard :: Board -> IO ()
> showBoard b = do putStrLn "Game Board:"
>                  putStrLn (unlines (map showRow b ++ [line] ++ [nums]))
>                  where
>                   showRow = map showPlayer
>                   line    = replicate cols '-'
>                   nums    = take cols ['0'..]
>
> showPlayer :: Player -> Char
> showPlayer O = 'O'
> showPlayer B = '.'
> showPlayer X = 'X'

----------------------------------------------------------------------

Game Rules for this program:
----------------------------
1. The game will start with player nought (O), which is human player. 
2. Computer will be cross (X), which always play after human's turn. 
3. Human player (O) required to perform his turn, 
    - by entering the column number. 
4. Computer will perform its move by game tree logic with minimax. 
5. The game will stop and announce the winner,
    - after any player achieved "connected 4",
    - vertically, horizontally or diagonally.

Winning examples:

- a board with noughts won horizontally

> test3 :: Board
> test3 = [[B,B,B,B,B,B,B],
>          [B,B,B,B,B,B,B],
>          [B,B,B,B,B,B,B],
>          [B,B,B,X,X,B,B],
>          [B,B,B,O,X,B,B],
>          [B,O,O,O,O,X,B]]

- a board with noughts won vertically

> test4 :: Board
> test4 = [[B,B,B,B,B,B,B],
>          [B,B,B,B,B,B,B],
>          [B,B,B,O,B,B,B],
>          [B,B,B,O,B,B,B],
>          [B,B,X,O,X,B,B],
>          [B,B,X,O,O,X,B]]

for ease, we define a "getCols" function 
- to extract the columns from the board:

> getCols :: Board -> [Row]
> getCols = transpose

for example, [[B,O], [B,X]] becomes [[B,B],[O,X]].

- a board with noughts won diagonally 
  (either ascending or decsending)

> test5 :: Board
> test5 = [[B,B,B,B,B,B,B],
>          [B,B,B,B,B,B,B],
>          [B,B,B,B,O,B,B],
>          [B,X,O,O,X,B,B],
>          [B,X,O,X,X,B,B],
>          [B,O,X,O,O,B,B]]

> test6 :: Board
> test6 = [[B,B,B,B,B,B,B],
>          [B,B,B,B,B,B,B],
>          [B,O,B,B,B,B,B],
>          [B,X,O,O,X,B,B],
>          [B,X,X,O,X,B,B],
>          [B,O,O,X,O,B,B]]

for ease, we define a "getDiags" function (crucial for "hasDiagonal" below)
- to get a list of diagonal lines with varies length from a board:

> getDiags :: Board -> [[Player]]
> getDiags [] = []  
> getDiags b  = getDiag b : getDiags (tail b)

A helper function "getDiag" for "getDiags" recursion case,
- to return a diagonal line with players for each recursion:

> getDiag :: Board -> [Player]
> getDiag []       = []
> getDiag [[]]     = []
> getDiag [xs]     = [head xs]
> getDiag (xs:xss) = head xs : getDiag (map tail xss)

For example, a board with a nought(O) winning diagonal line:
[[B,B,B,B,B,B,B],
 [B,B,B,B,B,B,B],
 [B,O,B,B,B,B,B],
 [B,X,O,O,X,B,B],  <-- "getDiag" will obtain [B,B,B,O,X,B] only
 [B,X,X,O,X,B,B],
 [B,O,O,X,O,B,B]]
Note: "getDiags" only able to access the "lower triangle of the board":
[[B,*,*,*,*,*,*],
 [B,B,*,*,*,*,*],
 [B,O,B,*,*,*,*],                   
 [B,X,O,O,*,*,*], --getDiags--> [[B,B,B,O,X,B],[B,O,O,O,O],[B,X,X,X],[B,X,O],[B,O],[B]]
 [B,X,X,O,X,*,*],
 [B,O,O,X,O,B,*]]
(What if the winning line appears in * instead?) * elements are inaccessible! 
Therefore, to check the "upper triangle", we need to transpose the board:
[[B,B,B,B,B,B,B],                [[B,B,B,B,B,B],
 [B,B,B,B,B,B,B],                 [B,B,B,X,X,O],
 [B,O,B,B,B,B,B],                 [B,B,B,O,O,X],
 [B,X,O,O,X,B,B], --transpose-->  [B,B,B,O,X,O],
 [B,X,X,O,X,B,B],                 [B,B,O,X,X,O],
 [B,O,O,X,O,B,B]]                 [B,B,B,B,B,B],
                                  [B,B,B,B,B,B]]
"getDiags" tranposed board = [[B,B,B,O,X,B],[B,B,B,X,B,B],[B,B,B,B,B],[B,B,B,B],[B,B,B],[B,B],[B]]

In conclusion, 
- we have to do (getDiags Board) and (getDiags (transpose Board)) in "hasDiagonal" function below!
  (where I did (check b) and (check (transpose b)) at the same time)

----------------------------------------------------------------------

Utility functions for the game logic
------------------------------------

Deciding player's turn
----------------------

A function "turn" to decide who's turn it is now:
- (based on latest board)
- to calculate the difference between O and X for each row
- if the sum for each row is +ve (no. of O > X), X should be next,
- if the sum is zero (no. of O = X), O should be next.

> turn :: Board -> Player
> turn b = if sum (map counting b) <= 0 then O else X

A helper function "counting" for "turn"
- to calculate the difference between O and X:

> counting :: Row -> Int
> counting  = foldr (\ x -> (+) (if x == O then 1 else 
>                               if x == X then -1 else 0)
>                   ) 0 -- case when encounter []

For example if the board has noughts > crosses: 
[[B,B,B,B,B,B,B],                       [0,
 [B,B,B,B,B,B,B],                        0,  
 [B,B,B,B,B,B,B],                        0,
 [B,B,B,X,X,B,B],  --(map counting b)--> -2,  --sum--> 1 
 [B,B,O,O,X,B,B],                        1,
 [B,O,O,X,O,X,O]]                        2,]
After sum is 1 (more than zero), therefore it will be cross turn next.

Following tests (type those in ghci) for "turn" function:
1. turn test1   - should return cross (X)
2. turn test2   - should return nought (O)
3. turn initial - should return nought (nought make his move first)

Deciding winning player
-----------------------

A function "hasWon" to check whether the player has won:

> hasWon :: Player -> Board -> Bool
> hasWon p b = hasCol p b || hasRow p b || hasDiagonal p b

A helper function "hasCol" for "hasWon"
- to check whether the player has acheived a connected column,
- we can use "getCols" to get columns as [Row] and process them with "hasRow":

> hasCol :: Player -> Board -> Bool
> hasCol p b = hasRow p (getCols b)

A helper function "hasRow" for "hasWon"
- to check whether the player has acheived a connected row,
- by checking any number of player value is >= win:

> hasRow :: Player -> Board -> Bool
> hasRow _ []       = False 
> hasRow p (xs:xss) = any ((>=win) . length) (filtering p xs) || hasRow p xss
>                   --any (>=win) (map length (split p xs))

A helper function "hasDiagonal" for "hasWon"
- to check whether the player has achieved a connected diagonal line:

> hasDiagonal :: Player -> Board -> Bool
> hasDiagonal p b = (check b || check (transpose b)) 
>                   -- checks for descending diagonal line. 
>                   || (check (map reverse b) || check (map reverse (transpose b)))
>                   -- check (map reverse b) checks for ascending.
>                   where 
>                    check bb = any (any ((>= win) . length) . filtering p) (getDiags bb)
>                      --any (>=win) (map length (concatMap (split p) (getDiags bb)))

A helper function "filtering" for "hasRow" & "hasDiagonal"
- to filter out non-specified player,
- and return a list of lists with specified player:

> filtering :: Player -> Row -> [[Player]]
> filtering _ []     = []
> filtering p (x:xs) 
>    | x == p    = (x : takeWhile (==p) xs) : filtering p (dropWhile (==p) xs)
>    | otherwise = filtering p xs

for example, (filtering X [B,X,O,X,X,X,X]) becomes [[X],[X,X,X,X]].

Following tests (type those in ghci):
1. hasRow O test3                   - should return True (False for hasCol and hasDiagonal)
2. hasRow X test3                   - should return False (same on hasCol and hasDiagonal)
3. hasCol O test4                   - should return True (False for hasRow and hasDiagonal)
4. hasCol X test4                   - should return False (same on hasRow and hasDiagonal)
5. hasDiagonal O test5/test6        - should return True (False for hasRow and hasCol)
6. hasDiagonal X test5/test6        - should return False (same on hasRow and hasCol)
7. hasWon O test3/test4/test5/test6 - should return True
8. hasWon X test3/test4/test5/test6 - should return False

Analysing Player's Action
--------------------------

A function "move" to analyse the action perform by the player,
and update the board:

> move :: Player -> Int -> Board -> Board
> move p i b = transpose (analyse p i (indexing (transpose b)))
>               where indexing = zip [0..]

Note: the indexes appear on the screen are [0..cols-1].

A helper function "analyse" for "move"
- to help analysing which point to place the player's move on:

> analyse :: Player -> Int -> [(Int, Row)] -> Board
> analyse _ _ []          = []
> analyse p i ((a,b):xs) 
>             | a == i    = adding p b : analyse p i xs
>             | otherwise = b : analyse p i xs

A helper function "adding" for "analyse"
- to help determine where in the specified column,
- should place the player's move on:

> adding :: Player -> Row -> Row
> adding p [x]            
>     | x == B             = [p]
>     | otherwise          = [x]
> adding p (x:y:xs) 
>     | x == B && (y /= B) = p : adding B (y:xs)
>     | otherwise          = x : adding p (y:xs)

Full Column Checker
--------------------
There might be the case where the column the player want to place is full,
and the computer also need a column checker to avoid placing on fulled column,
we need a function "fullCol" to avoid that:

> fullCol :: Int -> Board -> Bool
> fullCol c b = checkFull c (zip [0..] (getCols b))
> 
> checkFull :: Int -> [(Int, Row)] -> Bool
> -- no base case since there must be a value of c where (c == a)
> checkFull c ((a,b):xs) 
>             | a == c    = B `notElem` b
>             | otherwise = checkFull c xs 

In addition, we also can define a function "fullBoard"
- to check whether the board has full (no move can play further):

> fullBoard :: Int -> Board -> Bool
> fullBoard 0 _ = True
> fullBoard c b = fullCol (c-1) b && fullBoard (c-1) b

----------------------------------------------------------------------

Game Tree Strategy (minimax)
----------------------------
1. Produce the game tree with specified depth.
2. Label each leaf with winner (O or X), or B if not over, or draws.
3. Then work up the tree,
    - if O to play, take min of children (O < B < X)
    - if X to play, take max of children (O < B < X)
4. The best move will be the one of the leaves 
    - with same label as the root.
----------------------------

Game tree structure "Tree":

> data Tree a = Node a [Tree a]

A function "minimax" for the computer,
- to place the next best move according to the current board,
- and return a list of column numbers that can/might leads to winning/draw condition:

> minimax :: Board -> [Int]
> minimax board = [cols | cols <- map (first . headNode) childNodes, sameLabel cols childNodes]
>              where 
>               gameTree = evaluateTree (boardTree depth (-1,board))
>               -- tuple: (Int, Player), where:
>               first (a,_) = a  -- column choice
>               second (_,b) = b -- min or max, O or X for this col no. 
>               -- accessing different kind of node from the tree:
>               headNode (Node x _) = x      -- the head node of any section of tree
>               rootNode = headNode gameTree -- the root of the whole game tree
>               children (Node _ xs) = xs    -- the leaf nodes of any section of tree correspond to the head node
>               childNodes = children gameTree -- the leaves of the whole game tree correspond to the root node
>               -- checking whether the col no. in the list comprehension,
>               -- is the leaf/leaves with the same label as the root node:
>               sameLabel c (n:ns)
>                | c == first (headNode n) = second (headNode n) == second rootNode                                                        
>                | otherwise               = sameLabel c ns

A function "evaluateTree"
- to evaluate the tree with its node structure "(Int,Board)",
  - Int is the column placed by either computer (max) or player (min) 
    - depends on which depth of game tree it currently accessing
- and return a tree contains a node structure "(Int,Player)",
  - Player is the condition (won by O or X, or draw B) of the board,
  - determined by the column number placed by either the computer or player:

> evaluateTree :: Tree (Int, Board) -> Tree (Int, Player)
> evaluateTree (Node (c,b) [])
>             | hasWon X b = Node (c,X) [] -- max: computer won
>             | hasWon O b = Node (c,O) [] -- min: player won
>             | otherwise  = Node (c,B) [] -- draw condition
> evaluateTree (Node (c,b) xs) 
>             = Node (c, markNode (Node (c,b) xs)) (map evaluateTree xs)

A helper function "markNode"
- to mark whether the node is min (O) or max (X), or draw (B)

> markNode :: Tree (Int, Board) -> Player
> markNode (Node (c,b) [])
>           | hasWon X b = X -- max: computer won
>           | hasWon O b = O -- min: player won
>           | otherwise  = B -- draw condition
> markNode (Node (c,b) xs)
>             -- take maximum if it's computer's (X) turn
>           | turn b == X = maximum (map markNode xs)
>             -- take minimum if it's player O's turn
>           | otherwise   = minimum (map markNode xs)

A function "boardTree" to generate a game tree in "(Int,Board)" node structure,
- where Int is the possible column number they can choose, 
- and Board is the board after the move on column number:

> boardTree :: Int -> (Int, Board) -> Tree (Int, Board)
> boardTree 0 (c,b) = Node (c,b) []
> boardTree d (c,b) = Node (c,b) [boardTree (d-1) boards | boards <- possMoves b]
>                  where
>                   -- generate a list of (Int,Board) on current level of depth
>                   possMoves b' = [(col, move (turn b') col b') | col <- possCols b']
>                   -- generate a list of possible column numbers (where the column is not full yet)
>                   possCols b'' = [c | c <- [0..cols-1], not (fullCol c b'')]

If want to play the game, it's best to compile this code file with ghc compiler.
- to have a faster runtime for the game tree
- to get the best game experience with multiple interface transition 

----------------------------------------------------------------------

Main function for Connect 4 Game (the user interface)
---------------------------------

A main function to start up the game:

> main :: IO()
> main = do putStrLn "\ESC[2J"   -- clear screen
>           putStrLn "\ESC[0;0H" -- set the cursor's position to the beginning
>           putStrLn "Welcome to Connect Four Game!\n"
>           putStrLn "How to play?"
>           putStrLn "1. The game will start with nought (O), which is you."
>           putStrLn "2. Computer will be cross (X), which always play after you."
>           putStrLn "3. Enter the column number you want to drop at."
>           putStrLn "4. After your play, wait for computer to perform its move."
>           putStrLn "5. The first player who achieved a \"connected 4\" wins."
>           putStrLn "   (either vertically, horizontally or diagonally)\n"
>           putStrLn "Press Enter to start the game..."
>           getChar
>           start

A function "start" to start the game:

> start :: IO()
> start = do putStrLn "\ESC[2J"   -- clear screen
>            putStrLn "\ESC[0;0H" -- set the cursor's position to the beginning
>            putStrLn "Game Start!\n"
>            showBoard initial  
>            plays initial

A function "plays" to control the game
- mainly control who's turn it is:

> plays :: Board -> IO()
> plays b = do if turn b == O 
>              then do b' <- pNought b 
>                      checkBoard b'
>              else do b' <- pCross b 
>                      checkBoard b'

A helper functions, "pNought" and "pCross" for function plays
- to provide different interfaces on player nought (O) and computer cross (X):

> pNought :: Board -> IO Board
> pNought b = do putStrLn "Player nought's (O), make your move!"
>                putStrLn ("Enter your move (0-" ++ show (cols-1) ++ "): ")
>                m <- getInput
>                putStrLn " "
>                let b' = move O m b
>                showBoard b' 
>                return b'
>   where
>   -- get input from player, and check whether the input from player 
>   -- is a number, and it is in between 0 and (cols-1):
>   getInput = do m <- getLine
>                 case readMaybe m of -- read for valid number input
>                  Just x  -> (if inRange (0,cols-1) x then 
>                                -- this section test whether col x is full
>                                (if fullCol x b 
>                                 then do putStrLn ("Column "++show x++" is full! Please choose other column:") 
>                                         getInput              
>                                 else return x)
>                             else again)
>                  Nothing -> again
>   -- again will delete the inputs
>   again = do putStrLn "\ESC[1F\ESC[2K\ESC[1F"
>              getInput -- request inputs again 
>
> pCross :: Board -> IO Board
> pCross b = do putStrLn "Computer is thinking...Please wait for a while..."
>               -- get a list of best moves from minimax algorithm
>               let bestMoves = minimax b
>               -- get a random index of the list
>               let r = unsafePerformIO (randomRIO (0, length bestMoves -1))
>               -- assign the element with index r to m
>               let m = bestMoves !! r
>               -- perform move (X)
>               let b' = move X m b
>               putStrLn ("Computer placed cross (X) at column " ++ show m ++ ".\n")
>               showBoard b' 
>               return b'

A function "checkBoard"
- to check whether the specified player has won the game,
  (have to check the board instantly after every move)
- and produce either a winning message if player O won, 
  or a losing message if player X (computer) won the game.
- This function also return a char to state whats player's choice,
  on whether to start a new game, or just exit to the main page:

> checkBoard :: Board -> IO()
> checkBoard b 
>       | hasWon X b       = do putStrLn "You lose... Computer won the game..." 
>                               putStrLn "----------------------------------------------------"
>                               decision
>       | hasWon O b       = do putStrLn "Congratulation! You won the game!" 
>                               putStrLn "----------------------------------------------------"
>                               decision
>       | fullBoard cols b = do putStrLn "Draws! No one win..."
>                               putStrLn "----------------------------------------------------"
>                               decision
>       | otherwise        = plays b -- if no one win nor draw yet, continue the game
>       where
>        -- check which decision the player has chosen
>        decision = do putStrLn "Type (n/N) to start a new game, or (q/Q) to exit: "
>                      getChoice
>        -- a helper for "decision" to get choice from player
>        getChoice = do choice <- getLine
>                       validChoice (toUpper (head choice))
>        -- check whether the player has valid input: either n/N or q/Q
>        validChoice c 
>               | c == 'N'  = start  -- if n/N, start a new game
>               | c == 'Q'  = main   -- if q/Q, exit to main page
>               -- if none of these, delete the inputs
>               | otherwise = do putStrLn "\ESC[1F\ESC[2K\ESC[1F"
>                                getChoice -- request for the choice again