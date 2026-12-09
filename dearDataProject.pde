/*
Creative Coding Project

Animation Mode was inspired by examples from the
Generative Design project by Hartmut Bohnacker,
Benedikt Gross, Julia Laub and Claudius Lazzeroni.

The circular arrangement and interactive animation
concept were adapted and reinterpreted to visualise
my own Dear Data clothing dataset.
*/

Table myData;
int mode = 0; // 0=Grid, 1=Day, 2=Night, 3=Hair, 4=Animation
float modeAplha = 255;
float drawX;
float drawY;
float transition = 0;
CircleData[] circles = new CircleData[100];
float expandAmount;


void setup() {
  size(750, 750);
  myData = loadTable("DearDataProject.csv", "header");

  // random values for mode 4, spreading of the ring elements
  for (int i = 0; i < 100; i++)
  {
    circles[i] = new CircleData(
      random(-180, 180),
      random(-180, 180));
  }
}

void draw() {


  // night mode background switching
  if (mode == 2) {
    background(20);
  } else {  // day mode
    background(220);
  }

  drawGrid();
}


// method to switch between modes
void keyPressed()
{
  if (key == 'g')
  {
    mode = 0;
  }

  if (key == 'd')
  {
    mode = 1;
  }

  if (key == 'n')
  {
    mode = 2;
  }

  if (key == 'h')
  {
    mode = 3;
  }

  if (key == 'a')
  {
    mode = 4;
  }
}



// method to draw circles
void drawGrid() {

  // mode-0 grid position
  for (int row = 0; row < 10; row++) {
    for (int col = 0; col < 10; col++) {
      int gridX = 40 + col*75;
      int gridY = 20 + row*75;
      int dataIndex = (row * 10) + col;
      float circleSize = 45;

      // calculate the target circular layout used in Animation Mode
      int currentRadius = 250;
      int centreX = width / 2;
      int centreY = height / 2;
      float angle = radians(360.0 / 100.0);
      float circleX = centreX + cos(angle * dataIndex) *currentRadius;
      float circleY = centreY + sin(angle * dataIndex) * currentRadius;


      // smoothly transition between grid and ring layouts
      if (mode == 0) {
        transition -= 0.0001;
      }

      if (mode == 4) {
        circleSize = 20;
        transition += 0.0001;
      }
      transition = constrain(transition, 0, 1);

      // mode 2(night) orbits
      float orbitRadius =  10;
      float orbitX = gridX + cos(frameCount * 0.015 + dataIndex)* orbitRadius;
      float orbitY = gridY + sin(frameCount * 0.015 + dataIndex)* orbitRadius;


      // checks which data are NightData to tin them and vice versa
      TableRow dataRow = myData.getRow(dataIndex);
      boolean isNightData = isNightData(dataRow);


      // calculate drawX and drawY
      if (mode == 2 && isNightData) {
        drawX = orbitX;
        drawY = orbitY;
      } else {
        drawX = lerp(gridX, circleX, transition);
        drawY = lerp(gridY, circleY, transition);
      }

      // hair data represented through upward/downward movements
      if (mode == 3) {
        if (isHairUp(dataRow)) {
          drawY = gridY - abs(sin(frameCount * 0.04 + dataIndex)) * 30;
        } else {
          drawY = gridY + abs(sin(frameCount * 0.02 + dataIndex))* 30;
        }
      }



      if (mode == 4 && transition >= 1) {
        float mouseFactorX = mouseX / (float) width;
        float mouseFactorY = 1 - mouseY/ (float) height;
        float organisation = (mouseFactorX + mouseFactorY) / 2.0;
        float spreadX = circleX + circles[dataIndex].offsetX;
        float spreadY = circleY + circles[dataIndex].offsetY;

        float formationAmount = organisation/ 0.75;
        formationAmount = constrain(formationAmount, 0, 1);
        float formedX = lerp(spreadX, circleX, formationAmount);
        float formedY = lerp(spreadY, circleY, formationAmount);
        expandAmount = (organisation - 0.75) / 0.25;
        expandAmount = constrain(expandAmount, 0 ,1);
        float dynamicRadius = lerp(currentRadius, 350, expandAmount);
        float expandedCircleX = centreX + cos(angle * dataIndex) * dynamicRadius;
        float expandedCircleY = centreY + sin(angle * dataIndex) * dynamicRadius;



        drawX = lerp(formedX, expandedCircleX, organisation);
        drawY = lerp(formedY, expandedCircleY, organisation);
      }



      // highlight records matching the current Day/Night filter
      if ((mode == 2  && isNightData) || (mode == 1 && !isNightData)) {
        modeAplha = 255;
      } else if ((mode == 2 && !isNightData) || (mode == 1 && isNightData)) {
        modeAplha = 10;
      } else if (mode == 0) {
        modeAplha = 255;
      }

      if (mode == 1 && !isNightData) {
        circleSize = circleSize + sin(frameCount * 0.2 + dataIndex) * 3;
        modeAplha = 200 + sin(frameCount * 0.2 + dataIndex) * 55;
      }

      fill (
        dataRow.getInt("Top_R"),
        dataRow.getInt("Top_G"),
        dataRow.getInt("Top_B"),
        modeAplha);

      stroke(
        dataRow.getInt("Bottom_R"),
        dataRow.getInt("Bottom_G"),
        dataRow.getInt("Bottom_B"),
        modeAplha);
      strokeWeight(findStrokeWeight(dataRow));
      circle(drawX, drawY, circleSize);
      // inner cicrle to represent 'makeup' data recordings
      strokeWeight(1);
      circle(drawX, drawY, findMakeUpCircleSize(dataRow));
    }
  }
}
//method to identify is hair is up/down
boolean isHairUp (TableRow dataRow) {
  if (dataRow.getString("Hair").equals("Up")) {
    return true;
  } else {
    return false;
  }
}

// method to indentify if data was recorder in night-time(between 22:00 and 7:00)
boolean isNightData(TableRow dataRow) {
  String time = dataRow.getString("Time");
  time = time.substring(0, 2);
  int hour = Integer.parseInt(time);
  if (hour >= 22 ||hour< 7) {
    return true;
  } else return false;
}

// method to indentify stroke weight considering "jacket" data recording.
int findStrokeWeight(TableRow dataRow) {
  if (dataRow.getString("Jacket yes/no").equals("Yes")) {
    return 6;
  } else {
    return 4;
  }
}

//method to indentify the size of the inner-circle considering "make-up" data recording.
int findMakeUpCircleSize(TableRow dataRow) {
  if (dataRow.getString("Makeup").equals("Full coverage")) {
    return 15;
  } else if (dataRow.getString("Makeup").equals("Light coverage")) {
    return 8;
  } else return 0;
}

class CircleData {
  float offsetX;
  float offsetY;

  CircleData(float x, float y){
    offsetX = x;
    offsetY = y;
  }
}