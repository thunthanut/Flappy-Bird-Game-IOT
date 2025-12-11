const int buttonPin1 = 3;  // พินที่ต่อปุ่มกด
const int buttonPin2 = 4; 
int buttonState1 = 0;      
int buttonState2 = 0;

void setup() {
  pinMode(buttonPin1, INPUT_PULLUP);
  pinMode(buttonPin2, INPUT_PULLUP);
  Serial.begin(9600);
}

void loop() {
  buttonState1 = digitalRead(buttonPin1); 
  buttonState2 = digitalRead(buttonPin2); 
  if (buttonState1 == LOW) { 
    Serial.println("JUMP1"); 
    delay(50); 
  } else {
    Serial.println("FALL1"); 
  }

    if (buttonState2 == LOW) { 
    Serial.println("JUMP2"); 
    delay(50); 
  } else {
    Serial.println("FALL2"); 
  }

}