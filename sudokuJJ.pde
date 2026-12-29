/*Joseph Johnson hl58253
 *sudoku puzzle project
 *11/25/2026
 */


final int SEG_LEN = 9;
final int SEG_SIZE = 35;

//difficulties. 
//how many spots are prefilled on the boards
int easySpots = int(random(45, 50));
int mediumSpots = int(random(40, 45));
int hardSpots = int(random(35, 40));

//boards
int[] randRow = new int[SEG_LEN];
int[] randCol = new int[SEG_LEN];
int[] easyCols = new int[easySpots];
int[] easyRows = new int[easySpots];
int[] mediumCols = new int[mediumSpots];
int[] mediumRows = new int[easySpots];
int[] hardCols = new int[hardSpots];
int[] hardRows = new int[hardSpots];
int[][] easyBoard = new int[SEG_LEN][SEG_LEN];
int[][] gameBoard = new int[SEG_LEN][SEG_LEN];
int[][] solutionBoard = new int[SEG_LEN][SEG_LEN];
int[][] segXs = new int[SEG_LEN][SEG_LEN];
int[][] segYs = new int[SEG_LEN][SEG_LEN];
boolean[][] selCell = new boolean[SEG_LEN][SEG_LEN];
color[][] segColors = new color[SEG_LEN][SEG_LEN];
boolean cellSelected = false;
boolean hint = false;
boolean errors = false;
color normal = color(255, 245, 242);
color selected = color(0, 0, 255);
color error = color(255, 0, 0);

//selection squares
int[] opts = {1, 2, 3, 4, 5, 6, 7, 8, 9};
int[] optXs = new int[SEG_LEN];
int[] optYs = new int[SEG_LEN];
boolean[] selOpt = new boolean[SEG_LEN];
boolean optSelected = false;
color[] optColors = new color[SEG_LEN];

//gameFeatures
int playDiff = -1;
int hintButtonX = 25;
int hintButtonY = 360;
int hintButtonSize = 50;
int checkButtonWidth = 60;
int checkButtonHeight = 50;
int checkButtonX = 415;
int checkButtonY = 360;
int[] diffXs = new int[3];
int[] diffYs = new int[3];
int diffWidth = 85;
int diffHeight = 75;
String[] diffs = {"EASY", "MEDIUM", "HARD"};
boolean chosen = false;

//messageBoard 
int mbX = 83;
int mbY = 375;
int mbW = 320;
int mbH = 50;
int hintsUsed = 0;
int mistakes = 0;
String message = "waiting for an action...";
String errorFreeMessage = "No errors on this board";
String hintUsed = "Hint Used";
String errorMessage = "Errors Found";



void setup() {
  size(500, 500);
  setupBoard();
  generateBoards();
  setOpts();
}
void setOpts() {
  for (int i = 0; i < SEG_LEN; i++) {
    optXs[i] = width/6 + (SEG_SIZE*i) + 3;
    optYs[i] = height - (SEG_SIZE)*2;
    optColors[i] = normal;
    selOpt[i] = false;
  }
}

void setupBoard() {
  //setting colors, x's, y's
  for (int i = 0; i < SEG_LEN; i++) {
    for (int j = 0; j < SEG_LEN; j++) {
      segXs[i][j] = width/6 + SEG_SIZE*i;
      segYs[i][j] = height/10 + SEG_SIZE*j;
      segColors[i][j] = normal;
      selCell[i][j] = false;
      gameBoard[i][j] = 0;
    }
  }
  for (int i = 0; i < 3; i++) {
    diffXs[i] = width/7 +(i*125);
    diffYs[i] = height/2;
  }
}
void generateBoards() {
  for (int i = 0; i < SEG_LEN; i++) {
    randRow[i] = int(random(0, 9));
    randCol[i] = int(random(0, 9));
  }
  //undo the unrandomness
  solutionBoard[0][0] = int(random(4, 10));

  prependBoard(solutionBoard);
  solve(solutionBoard, 0, 0);
  for (int i = 0; i < easySpots; i++) {
    easyRows[i] = int(random(0, 9));
    easyCols[i] = int(random(0, 9));
  }
  for (int i = 0; i < mediumSpots; i++) {
    mediumRows[i] = int(random(0, 9));
    mediumCols[i] = int(random(0, 9));
  }
  for (int i = 0; i < hardSpots; i++) {
    hardRows[i] = int(random(0, 9));
    hardCols[i] = int(random(0, 9));
  }
}

void prependBoard(int[][] board) {
  for (int i = 0; i < SEG_LEN; i++) {
    int option = int(random(1, 10));
    while (!validSpot(board, randRow[i], randCol[i], option)) {
      option = int(random(1, 10));
    }
    board[randRow[i]][randCol[i]] = option;
  }
}


boolean validSpot(int[][] board, int row, int col, int option) {
  //checking perpendicular row and col
  for (int i = 0; i < SEG_LEN; i++) {
    if (board[row][i] == option || board[i][col] == option) {
      return false;
    }
  }
  //check 3by3 subgrid
  int startRow = row - (row%3);
  int startCol = col - (col%3);
  for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 3; j++) {
      if (board[i+startRow][j+startCol] == option) {
        return false;
      }
    }
  }
  return true;
}

boolean solve(int[][] board, int row, int col) {
  //base case
  if (row == 8 && col == 9) {
    return true;
  }
  //if at last col, go to next row and start at first col
  if (col == 9) {
    row++;
    col = 0;
  }
  if (board[row][col] != 0) {
    return solve(board, row, col+1);
  }
  for (int i = 1; i < 10; i++) {
    if (validSpot(board, row, col, i)) {
      board[row][col] = i;
      if (solve(board, row, col+1)) {
        return true;
      }
      board[row][col] = 0;
    }
  }
  return false;
}


void draw() {
  drawBackground();
  drawTitle();
  if (playDiff < 0) {
    drawIntro();
  } else {
    if (!gameOver()) {
      setStartingValues();
      drawBoard();
      drawOpts();
      drawButtons();
      changeCellColor();
      changeOptColor();
      makeChoice();
      drawMessageBoard();
      if(errors){
        checkCells();
      }
      if(hint){
        giveHint();
      }
    } else {
      drawGameOver();
    }
  }
}
void drawBackground(){
  fill(75,75,150);
  int rectW = 87;
  int rectX = -5;
  int rectY = 0;
  int rectH = 50; 
  strokeWeight(2);
  while(rectY< height){
    rect(rectX, rectY,rectW, rectH);
    rectX+= rectW/2;
    if(rectX > width){
      rectY+=rectH;
      rectX = -5;
  }
  }
  fill(150);
  rect(segXs[0][0]-68,segYs[0][0]-20, width-30,height-105);
}
void setStartingValues() {
  if (playDiff == 0) {
    //easy
    for (int i = 0; i < easySpots; i++) {
      gameBoard[easyCols[i]][easyRows[i]] = solutionBoard[easyCols[i]][easyRows[i]];
    }
  } else if (playDiff == 1) {
    //medium
    for (int i = 0; i < mediumSpots; i++) {
      gameBoard[mediumRows[i]][mediumCols[i]] = solutionBoard[mediumRows[i]][mediumCols[i]];
    }
  } else if (playDiff == 2) {
    //hard
    for (int i = 0; i < hardSpots; i++) {
      gameBoard[hardRows[i]][hardCols[i]] = solutionBoard[hardRows[i]][hardCols[i]];
    }
  }
}

void drawMessageBoard(){
 fill(#FAFA90);
 rect(mbX,mbY,mbW,mbH);
 fill(0);
 text(message, mbX+175, mbY+30);
 textSize(11);
 text("Hints : " + hintsUsed, mbX+23, mbY+15);
 text("Mistakes : " + mistakes, mbX+30, mbY+45);
}

void drawTitle() {
  textSize(20);
  fill(150);
  noStroke();
  rect(width/2-60, 5, 120, 30,5);
  fill(0);
  text("Joe's Sudoku", width/2, 25);
  stroke(1);
}

void drawIntro() {
  fill(220);
  rect(width/13, height/10, width-width/6, height-height/3, 5);
  fill(0);
  textSize(25);
  textAlign(CENTER);
  text("Welcome to Joe's Sudoku", width/2, height/4);
  textSize(12);
  text("Select your Difficulty", width/2, height/3);
  for (int i = 0; i < 3; i++) {
    fill(220);
    rect(diffXs[i], diffYs[i], diffWidth, diffHeight);
    fill(0);
    text(diffs[i], diffXs[i]+40, diffYs[i]+50);
  }
}

void makeChoice() {
  if (cellSelected && optSelected) {
    for (int i = 0; i < SEG_LEN; i++) {
      if (selOpt[i] == true) {
        updateBoard(i+1);
        cellSelected = false;
        optSelected = false;
        clearOpts();
        clearCells();
        break;
      }
    }
  }
}

void updateBoard(int num) {
  for (int i = 0; i < SEG_LEN; i++) {
    for (int j = 0; j < SEG_LEN; j++) {
      if (selCell[i][j] == true) {
        gameBoard[i][j] = num;
        selCell[i][j] = false;
      }
    }
  }
}

void drawBoard() {
  for (int i = 0; i < SEG_LEN; i++) {
    for (int j = 0; j < SEG_LEN; j++) {
      fill(segColors[i][j]);
      strokeWeight(4);
      line(segXs[0][0], segYs[0][3], segXs[8][0]+SEG_SIZE, segYs[0][3]);
      line(segXs[0][0], segYs[0][6], segXs[8][0]+SEG_SIZE, segYs[0][6]);
      line(segXs[3][0], segYs[0][0], segXs[3][0], segYs[0][8]+SEG_SIZE);
      line(segXs[6][0], segYs[0][0], segXs[6][0], segYs[0][8]+SEG_SIZE);
      strokeWeight(2);
      rect(segXs[i][j], segYs[i][j], SEG_SIZE, SEG_SIZE);
      fill(0);
      textSize(20);
      if (gameBoard[i][j] != 0) {
        text(gameBoard[i][j], segXs[i][j]+SEG_SIZE/2.5, segYs[i][j]+SEG_SIZE/1.5);
      }
    }
  }
}

void drawOpts() {
  fill(150);
  noStroke();
  rect(optXs[0]-10,optYs[0]-7, SEG_SIZE*9.5,SEG_SIZE+15,5);
  stroke(0);
  strokeWeight(2);
  for (int i = 0; i < SEG_LEN; i++) {
    fill(optColors[i]);
    rect(optXs[i], optYs[i], SEG_SIZE, SEG_SIZE);
    fill(0);
    textSize(20);
    text(opts[i], optXs[i]+SEG_SIZE/2.5, optYs[i]+SEG_SIZE/1.5);
  }
  strokeWeight(2);
}

void drawButtons() {
  fill(255, 255, 0);
  rect(hintButtonX, hintButtonY, hintButtonSize, hintButtonSize);
  fill(0);
  text("Hint", hintButtonX+25, hintButtonY+25);
  fill(0, 255, 255);
  rect(checkButtonX, checkButtonY, checkButtonWidth, checkButtonHeight);
  fill(0);
  text("Check", checkButtonX+30, checkButtonY+25);
  text("Board", checkButtonX+30, checkButtonY+45);
}

void changeCellColor() {
  for (int i = 0; i < SEG_LEN; i++) {
    for (int j = 0; j < SEG_LEN; j++) {
      if (selCell[i][j] == true) {
        segColors[i][j] = selected;
      }
    }
  }
}

void changeOptColor() {
  for (int i = 0; i < SEG_LEN; i++) {
    if (selOpt[i] == true) {
      optColors[i] = selected;
    }
  }
}

void checkCells() {
  int numErrors = 0;
  for (int i = 0; i < SEG_LEN; i++) {
    for (int j = 0; j < SEG_LEN; j++) {
      if (gameBoard[i][j] != 0 &&
        gameBoard[i][j] != solutionBoard[i][j]) {
        segColors[i][j] = error;
        mistakes++;
        numErrors ++;
        message = errorMessage;
      }
    }
  }
  if(numErrors == 0){
    message = errorFreeMessage;
  }
  errors = false;
}

void giveHint(){
  int randRow;
  int randCol;
  while(hint){
    randRow = int(random(0,9));
    randCol = int(random(0,9));
    if(gameBoard[randRow][randCol] == 0){
      gameBoard[randRow][randCol] = solutionBoard[randRow][randCol];
      hint = false;
      message = hintUsed;
      hintsUsed++;
      
    }
  }
}

void mousePressed() {
  if (chosen) {
    for (int i = 0; i < SEG_LEN; i++) {
      for (int j = 0; j < SEG_LEN; j++) {
        if (mouseX > segXs[i][j] && mouseX < segXs[i][j] + SEG_SIZE &&
          mouseY > segYs[i][j] && mouseY < segYs[i][j] + SEG_SIZE) {
          if (!cellSelected) {
            cellSelected = true;
            selCell[i][j] = true;
          } else {
            clearCells();
            selCell[i][j] = true;
          }
        }
      }
    }
    for (int i = 0; i < SEG_LEN; i++) {
      if (mouseX > optXs[i] && mouseX < optXs[i] + SEG_SIZE &&
        mouseY > optYs[i] && mouseY < optYs[i] + SEG_SIZE) {
        if (!optSelected) {
          optSelected = true;
          selOpt[i] = true;
        } else {
          clearOpts();
          selOpt[i] = true;
        }
      }
    }
    //hint button
    if (mouseX > hintButtonX && mouseX < hintButtonX + hintButtonSize &&
      mouseY > hintButtonY && mouseY < hintButtonY + hintButtonSize) {
      hint = true;
    }
    //check board button
    if (mouseX > checkButtonX && mouseX < checkButtonX + checkButtonWidth &&
      mouseY > checkButtonY && mouseY < checkButtonY + checkButtonHeight) {
      errors = true;
    }
  }
  //selecting difficulties
  if (!chosen) {
    for (int i = 0; i < 3; i++) {
      if (mouseX > diffXs[i] && mouseX < diffXs[i]+diffWidth &&
        mouseY > diffYs[i] && mouseY < diffYs[i] + diffHeight) {
        playDiff = i;
        chosen = true;
      }
    }
  }
}


void clearOpts() {
  for (int i = 0; i < SEG_LEN; i++) {
    selOpt[i] = false;
    optColors[i] = normal;
  }
}
void clearCells() {
  for (int i = 0; i < SEG_LEN; i++) {
    for (int j = 0; j < SEG_LEN; j++) {
      selCell[i][j] = false;
      segColors[i][j] = normal;
    }
  }
}

boolean gameOver() {
  for (int i = 0; i < SEG_LEN; i++) {
    for (int j = 0; j < SEG_LEN; j++) {
      if (gameBoard[i][j] != solutionBoard[i][j]) {
        return false;
      }
    }
  }
  return true;
}

void drawGameOver() {
  background(0);
  fill(255);
  text("Congratulations", width/2, height/2);
}
