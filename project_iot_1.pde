import processing.serial.*;
import processing.sound.*;

// Players
float bird1Y = 300, bird2Y = 300;
float birdX1 = 100, birdX2 = 200;
float velocity1 = 0, velocity2 = 0;
float gravity = 0.3;
float jumpForce = -6;

Serial myPort;
boolean gameStarted = false;

// Obstacles
Pipe p1 = new Pipe();
Pipe p2 = new Pipe();
Pipe p3 = new Pipe();

boolean gameOver1 = false;
boolean gameOver2 = false;
int score1 = 0, score2 = 0;
int highscore1 = 0, highscore2 = 0;
int point = 1;

// Arduino input states
boolean isPressing1 = false;
boolean isPressing2 = false;
PImage bird1, bird2;

SoundFile jumpSound;
SoundFile backSound;
void setup() {
  size(500, 600);
  p1.x = width + 50;
  p2.x = width + 220;
  p3.x = width + 370;
  bird1 = loadImage("roblox_1.jpg");
  bird2 = loadImage("roblox_2.jpg");
  myPort = new Serial(this, "COM11", 9600);
  myPort.bufferUntil('\n');
  jumpSound = new SoundFile(this, "boing.mp3");
  backSound = new SoundFile(this,"8bitadventure.mp3");
backSound.loop();
backSound.amp(0.2);
}


void serialEvent(Serial myPort) {
  String data = myPort.readString().trim();
  if (data.equals("JUMP1")) {
    isPressing1 = true;
    if(!gameOver1){
       playJumpSound();
    }
    if (!gameStarted) gameStarted = true;
  } else if (data.equals("FALL1")) {
    isPressing1 = false;
  }
  if (data.equals("JUMP2")) {
    isPressing2 = true;
     if(!gameOver2){
       playJumpSound();
    }
    if (!gameStarted) gameStarted = true;
  } else if (data.equals("FALL2")) {
    isPressing2 = false;
  }
}
void playJumpSound() {
  if (jumpSound != null) {
    jumpSound.play();
   
    System.out.println("JUMPPPP");
  }
}

void draw() {
  background(102, 255, 255);
  p1.pipe();
  p2.pipe();
  p3.pipe();
  image(bird1, birdX1, bird1Y, 40, 40);
  image(bird2, birdX2, bird2Y, 40, 40);

  if (!gameStarted) {
    textSize(24);
    fill(255);
    textAlign(CENTER);
    text("Press Button to Start", width / 2, height / 2 - 50);
    return;
  }

  if (!gameOver1) {
    if (isPressing1) {
      velocity1 += jumpForce;
      velocity1 = constrain(velocity1, -5, 5);
    } else {
      velocity1 += gravity;
    }
    bird1Y += velocity1;
  } else {
    velocity1 += gravity;
    bird1Y += velocity1;
   
  }

  if (!gameOver2) {
    if (isPressing2) {
      velocity2 += jumpForce;
      velocity2 = constrain(velocity2, -5, 5);
    } else {
      velocity2 += gravity;
    }
    bird2Y += velocity2;
  } else {
    velocity2 += gravity;
    bird2Y += velocity2;
  
  }

  play();
  checkCollision(p1);
  checkCollision(p2);
  checkCollision(p3);
}

void play() {
 if (!gameOver1 || !gameOver2) {
    float speed = min(2.5 + ((score1 + score2) * 0.1), 10);
    p1.x -= speed;
    p2.x -= speed;
    p3.x -= speed;
  }

  textSize(24);
  fill(0);
  text("P1: " + (gameOver1 ? "X" : score1), width / 4, 30);
  text("P2: " + (gameOver2 ? "X" : score2), 3 * width / 4, 30);

  if (gameOver1 && gameOver2) {
    backSound.cue(0);
    backSound.pause();
    textSize(16);
    fill(0);
    textAlign(CENTER);
    text("Click to Restart", width / 2, height / 2);
    text("P2 Score: " + score2, width / 2, height / 2 - 20);
    text("P1 Score: " + score1, width / 2, height / 2 - 40);
    text("High P2: " + highscore2, width / 2, height / 2 - 60);
    text("High P1: " + highscore1, width / 2, height / 2 - 80);

    if (mousePressed) {
      delay(900);
      resetGame();
    }
  }
}

void checkCollision(Pipe pipe) {
  if (!gameOver1 && (bird1Y < pipe.top || bird1Y > height - pipe.bottom) && birdX1 > pipe.x && birdX1 < pipe.x + pipe.w) {
    gameOver1 = true;
    if (score1 > highscore1) highscore1 = score1;
  }
  if (!gameOver2 && (bird2Y < pipe.top || bird2Y > height - pipe.bottom) && birdX2 > pipe.x && birdX2 < pipe.x + pipe.w) {
    gameOver2 = true;
    if (score2 > highscore2) highscore2 = score2;
  }
}

void resetGame() {
  backSound.loop();
    backSound.amp(0.2);
  if (gameOver1) {
    bird1Y = 300;
    velocity1 = 0;
    gameOver1 = false;
    score1 = 0;
  }
  if (gameOver2) {
    bird2Y = 300;
    velocity2 = 0;
    gameOver2 = false;
    score2 = 0;
  }
  if (!gameOver1 && !gameOver2) {
    p1 = new Pipe();
    p1.x = width + 50;
    p2 = new Pipe();
    p2.x = width + 220;
    p3 = new Pipe();
    p3.x = width + 370;
  }
  gameStarted = false;
}

class Pipe {
  float top = randomHeight();
  float bottom = randomHeight();
  float x = width + 150;
  float w = 70;
  color pipeColor = color(0, 255, 0);

  Pipe() {
    reset();
  }

  float randomHeight() {
    return Math.min(240, random(height / 1.8));
  }

  void pipe() {
    fill(pipeColor);
    rect(x, 0, w, top);
    rect(x, height - bottom, w, bottom);
    if (x < -25) {
      if (!gameOver1) score1 += point;
      if (!gameOver2) score2 += point;
      reset();
    }
  }

  void reset() {
    x = width;
    top = randomHeight();
    bottom = randomHeight();
  }
}
