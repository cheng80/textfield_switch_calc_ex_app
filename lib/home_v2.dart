import 'package:flutter/material.dart';

enum CALC_TYPE {ADD, SUB, MULTI, DIV}

class HomeV2 extends StatefulWidget {
  const HomeV2({super.key});
  
  @override
  State<HomeV2> createState() => _HomeV2State();
}

class _HomeV2State extends State<HomeV2> {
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
  void dispose() {
    // Dispose all TextEditingControllers to avoid memory leaks
    for (final c in inputField_ConList) {
      c.dispose();
    }
    for (final c in resultField_ConList) {
      c.dispose();
    }
    super.dispose();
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: (){
                          calcFn();
                        },
                        style: _actionButtonStyle(Colors.blue),
                        child: Text('계산하기', style: TextStyle(fontSize: 20, color: Colors.white))
                      ),
                      SizedBox(width: 20),
                      TextButton(
                        onPressed: (){
                            resetResult();
                        },
                        style: _actionButtonStyle(Colors.red),
                        child: Text('지우기', style: TextStyle(fontSize: 20, color: Colors.white))
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                                        onChanged: (value){ 
                                          resultSwitchStateList[i] = value;
                                          setState(() {});
                                        },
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
  // 공통 버튼 스타일을 반환
  ButtonStyle _actionButtonStyle(Color color) {
    return TextButton.styleFrom(
      minimumSize: Size(140, 40),
      backgroundColor: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(5),
        ),
      ),
    );
  }

  //소수점이 있으면 소수점 셋째자리까지 반올림하여 반환, 소수점이 없으면 정수로 반환하여 문자열로 변환
  String formatNumber(double n) { 

    return n % 1 == 0
      ? n.toInt().toString()  // 정수로 변환
      : n.toStringAsFixed(3)                    // 소수점 셋째자리까지 반올림
        .replaceAll(RegExp(r'0+$'), '')       // 끝의 0 제거
        .replaceAll(RegExp(r'\.$'), '');      // 마지막이 .이면 제거
  }

  // 입력 필드를 파싱하여 double 리스트를 반환.
  // 파싱 실패 시 null을 반환.
  List<double>? _parseInputs() {
    final values = <double>[];
    for (var i = 0; i < inputField_ConList.length; i++) {
      final txt = inputField_ConList[i].text.trim();
      final v = double.tryParse(txt);
      if (v == null) {
        // invalid input: clear that input and bail out
        inputField_ConList[i].text = '';
        return null;
      }
      values.add(v);
    }
    return values;
  }

  // 결과 필드 전체를 비웁니다.
  void _clearResultFields() {
    for (var con in resultField_ConList) {
      con.text = '';
    }
  }

  calcFn() {
    final nums = _parseInputs();

    if (nums == null) {
      // 입력 파싱 실패
      snackBarFunction(context, '숫자를 입력하세요.', 1, Colors.red);
      _clearResultFields();
      FocusScope.of(context).unfocus();
      return;
    }

    final a = nums[0];
    final b = nums[1];

    for (var i = 0; i < resultField_ConList.length; i++) {
      if (!resultSwitchStateList[i]) {
        resultField_ConList[i].text = '';
        continue;
      }

      if (i == 3 && b == 0) {
        // division by zero
        resultField_ConList[i].text = '계산 불가';
        continue;
      }

      final value = calcNum(a, b, CALC_TYPE.values[i]);
      resultField_ConList[i].text = formatNumber(value);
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
        content: Center(
          child: Text(msg),
        ),
        backgroundColor: color,
        duration: Duration(seconds: duration), 
      ),
    );
  }
  //------------------------------
}