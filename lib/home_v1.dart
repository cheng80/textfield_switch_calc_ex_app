import 'package:flutter/material.dart';

enum CALC_TYPE {ADD, SUB, MULTI, DIV}

class HomeV1 extends StatefulWidget {
  const HomeV1({super.key});
  
  @override
  State<HomeV1> createState() => _HomeV1State();
}

class _HomeV1State extends State<HomeV1> {
  //Property
  //late 는 초기화를 나중으로 미룸
  late List<TextEditingController> inputField_ConList;
  late List<TextEditingController> resultField_ConList;
  late List<bool> resultSwitchStateList;
  late List<String> textFieldNameList;
  late List<String> inputFieldNameList;
  late List<String> switchNameList;
  
  @override
  void initState() {
    super.initState();
    
    inputField_ConList = List.generate(2, (_)=>TextEditingController());
    resultField_ConList = List.generate(4, (_)=>TextEditingController());
    
    resultSwitchStateList = List.filled(4, true);
    textFieldNameList = ['덧셈 결과', '뺄셈 결과', '곱셈 결과', '나눗셈 결과'];
    inputFieldNameList = ["첫번째 숫자를 입력하세요.", "두번째 숫자를 입력하세요."];
    switchNameList = ["덧셈 :", "뺄셈 :", "곱셈 :", "나눗셈 :"];
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus(); //버튼이나 키보드, 인풋 박스 이외에 터치 하면 언포커스
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("간단한 계산기"),
          backgroundColor: Colors.blue,
        ),
        body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: SingleChildScrollView(
            child: Center(
              child: Column(
                spacing: 10,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  for (int i = 0; i < inputField_ConList.length; i++)
                    TextField(
                      controller: inputField_ConList[i],
                      decoration: InputDecoration(
                        labelText: inputFieldNameList[i],
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  SizedBox(height: 20),
                  Row(
                    spacing: 20,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: (){
                          calcFn();
                        },
                        style: TextButton.styleFrom(
                          minimumSize: Size(140, 40),
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(5),
                            ),
                          ),
                        ),
                        child: Text('계산하기', style: TextStyle(fontSize: 20, color: Colors.white))
                      ),
                      TextButton(
                        onPressed: (){
                            resetResult();
                        },
                        style: TextButton.styleFrom(
                          minimumSize: Size(140, 40),
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(5),
                            ),
                          ),
                        ),
                        child: Text('지우기', style: TextStyle(fontSize: 20, color: Colors.white))
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 0,
                    children: [
                      for (int i = 0; i < switchNameList.length; i++)  
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                          child: Row(
                            children: [
                              Row(
                                children: [
                                  Text(switchNameList[i]), 
                                  SizedBox(
                                    width: 35,
                                    child: Transform.scale(
                                      scale: 0.6,
                                      child: Switch(
                                        value: resultSwitchStateList[i], 
                                        onChanged: (value) { 
                                          resultSwitchStateList[i] = value; 
                                          setState(() {}); 
                                        }
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),              
                        
                    ],
                  ),
                  for (int i = 0; i < resultSwitchStateList.length; i++)
                    TextField(
                      controller: resultField_ConList[i],
                      readOnly : true,
                      decoration: InputDecoration(
                        labelText: textFieldNameList[i],
                        border: OutlineInputBorder(),
                      ),
                    ),
                  
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  //--------Functions ------------

  //소수점이 있으면 소수점 둘째자리에서 반올림 하여 반환, 소수점이 없으면 정수로 반환 하여 스트링으로 변환
  String formatNumber(double n) { 

    return n % 1 == 0
      ? n.toInt().toString()  // 정수로 변환
      : n.toStringAsFixed(3)                    // 소수점 셋째자리까지 반올림
        .replaceAll(RegExp(r'0+$'), '')       // 끝의 0 제거
        .replaceAll(RegExp(r'\.$'), '');      // 마지막이 .이면 제거
  }

  calcFn()
  {
    List<String>textData = List.filled(inputField_ConList.length, "");
    List<bool>numError = List.filled(inputField_ConList.length, false);
    List<double?> num = List.filled(inputField_ConList.length, 0);
    

    for (var i = 0; i < inputField_ConList.length; i++) {
      textData[i] = inputField_ConList[i].text.trim();
     
      num[i] = double.tryParse(textData[i]);
      if (num[i] == null) { //숫자 필드가 공백이거나 숫자가 아니면
        numError[i] = true;
        inputField_ConList[i].text = "";
      }
    }

  
    if(numError[0] || numError[1]){
      snackBarFunction(context, "숫자를 입력하세요.", 1, Colors.red);
      for (var con in resultField_ConList) {
        con.text = "";
      }
      
    }else 
    {
      for (var i = 0; i < resultField_ConList.length; i++) {
        //print("i : $i => ${CALC_TYPE.values[i]}, ${resultSwitchStateList[i]}");
        if(resultSwitchStateList[i]){
          if(i!=3)resultField_ConList[i].text = formatNumber(calcNum(num[0]!, num[1]!, CALC_TYPE.values[i]));
          else 
          {
            if(num[1] == 0){
              resultField_ConList[3].text = "계산 불가";
            }else{
              resultField_ConList[i].text = formatNumber(calcNum(num[0]!, num[1]!, CALC_TYPE.values[i]));
            }
          }
        }
        else {
          resultField_ConList[i].text = "";
        }
      }
      
    }
    FocusScope.of(context).unfocus();
  }

  double calcNum(double num1, double num2, CALC_TYPE calcType)
  {
    double resultNum = 0;
    switch (calcType) {
      case CALC_TYPE.ADD:
        resultNum = num1 + num2;
        break;
      case CALC_TYPE.SUB:
       resultNum = num1 - num2;
       break;
      case CALC_TYPE.MULTI:
       resultNum = num1 * num2;
       break;
      case CALC_TYPE.DIV:
       resultNum = num1 / num2;
       break;
    }
    return resultNum;
  }

  resetResult()
  {
    for (var i = 0; i < inputField_ConList.length; i++) {
      inputField_ConList[i].text = "";
    }
    for (var i = 0; i < resultField_ConList.length; i++) {
      resultField_ConList[i].text = "";
      resultSwitchStateList[i] = true;
    }
    FocusScope.of(context).unfocus(); 
    //state 갱신
    setState(() {});
  }

  snackBarFunction(BuildContext ctx, String msg, [int duration = 3, Color color = Colors.blue])
  {
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar( //SnackBar 는 디자인
        content: Align(
          alignment: AlignmentGeometry.center,
          child: Text(msg)
        ),
        backgroundColor: color,
        duration: Duration(seconds: duration), 
      ),
    );
  }
  //———————————————
}