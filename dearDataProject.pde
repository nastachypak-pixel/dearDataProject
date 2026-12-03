Table myData;
boolean isNight = false;
int modeAplha = 255;

void setup() {
  size(750, 750);
  myData = loadTable("DearDataProject.csv", "header");
}

void draw() {
  if (isNight) {
    background(20);
  } else {
    background(220);
  }

  drawGrid();
}
void keyPressed() {
  if (key == 'n') {
    isNight = true;
  }

  if (key == 'd') {
    isNight = false;
  }
}

boolean isNightData(TableRow dataRow) {
  String time = dataRow.getString("Time");
  time = time.substring(0, 2);
  int hour = Integer.parseInt(time);
  if (hour >= 22 ||hour< 7) {
    return true;
  } else return false;
}

void drawGrid() {
  for (int row = 0; row < 10; row++) {
    for (int col = 0; col < 10; col++) {
      int x = 40 + col*75;
      int y = 20 + row*75;
      int dataIndex = (row * 10) + col;
      TableRow dataRow = myData.getRow(dataIndex);
      boolean isNightData = isNightData(dataRow);
      if ((isNight && isNightData)|| (!isNight && !isNightData)){
      modeAplha = 255;
      }else if ((isNight && !isNightData)|| (!isNight && isNightData)){ 
      modeAplha = 10;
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
      circle(x, y, 45);
      strokeWeight(1);
      circle(x, y, findMakeUpCircleSize(dataRow));
    }
  }
}

int findStrokeWeight(TableRow dataRow) {
  if (dataRow.getString("Jacket yes/no").equals("Yes")) {
    return 6;
  } else {
    return 4;
  }
}

int findMakeUpCircleSize(TableRow dataRow) {
  if (dataRow.getString("Makeup").equals("Full coverage")) {
    return 15;
  } else if (dataRow.getString("Makeup").equals("Light coverage")) {
    return 8;
  } else return 0;
}
