import 'package:flutter/material.dart';

enum CALC_TYPE {ADD, SUB, MULTI, DIV}

class HomeV3 extends StatefulWidget {
  const HomeV3({super.key});
  
  @override
  State<HomeV3> createState() => _HomeV3State();
}

class _HomeV3State extends State<HomeV3> {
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
    switchNameList = ["덧셈 : ", "뺄셈 : ", "곱셈 : ", "나눗셈 : "];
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
                    InputFieldWidget(
                      controller: inputField_ConList[i],
                      label: inputFieldNameList[i],
                      keyboardType: TextInputType.number,
                    ),
                  SizedBox(height: 20),
                  ActionButtonsRow(
                    onCalculate: calcFn,
                    onReset: resetResult,
                    calcStyle: _actionButtonStyle(Colors.blue),
                    resetStyle: _actionButtonStyle(Colors.red),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < switchNameList.length; i++)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                          child: CalcSwitch(
                            label: switchNameList[i],
                            value: resultSwitchStateList[i],
                            onChanged: (v) => setState(() => resultSwitchStateList[i] = v),
                          ),
                        ),
                    ],
                  ),
                  for (int i = 0; i < resultSwitchStateList.length; i++)
                    ResultFieldWidget(
                      controller: resultField_ConList[i],
                      label: textFieldNameList[i],
                    ),
                  SizedBox(height:20),
                  ActionButton(
                    btnText: "1Page이동",
                    onCallBack: (){
                      Navigator.pushNamed(context, '/1st');
                    },
                    btnStyle: _actionButtonStyle(Colors.cyan),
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
  // 파싱 실패 시 잘못된 입력이 있는 필드들을 모두 초기화하고 null을 반환.
  List<double>? _parseInputs() {
    final values = <double>[];
    var hasError = false;
    
    // 모든 필드를 검사
    for (var i = 0; i < inputField_ConList.length; i++) {
      final txt = inputField_ConList[i].text.trim();
      final v = double.tryParse(txt);
      if (v == null) {
        // 잘못된 입력 표시
        hasError = true;
        inputField_ConList[i].text = '';
      } else {
        values.add(v);
      }
    }
    
    // 하나라도 잘못된 입력이 있으면 null 반환
    return hasError ? null : values;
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

// 작은 재사용 위젯들
class InputFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;

  const InputFieldWidget({super.key, required this.controller, required this.label, this.keyboardType});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        keyboardType: keyboardType,
      ),
    );
  }
}

class ResultFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const ResultFieldWidget({super.key, required this.controller, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}

class CalcSwitch extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const CalcSwitch({super.key, required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label),
        SizedBox(
          width: 35,
          child: Transform.scale(
            scale: 0.6,
            child: Switch(
              value: value,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class ActionButtonsRow extends StatelessWidget {
  final VoidCallback onCalculate;
  final VoidCallback onReset;
  final ButtonStyle calcStyle;
  final ButtonStyle resetStyle;

  const ActionButtonsRow({super.key, required this.onCalculate, required this.onReset, required this.calcStyle, required this.resetStyle});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: onCalculate,
          style: calcStyle,
          child: Text('계산하기', style: TextStyle(fontSize: 20, color: Colors.white)),
        ),
        SizedBox(width: 20),
        TextButton(
          onPressed: onReset,
          style: resetStyle,
          child: Text('지우기', style: TextStyle(fontSize: 20, color: Colors.white)),
        ),
      ],
    );
  }
}

class ActionButton extends StatelessWidget {
  final String btnText;
  final VoidCallback onCallBack;
  final ButtonStyle btnStyle;


  const ActionButton({super.key, required this.btnText, required this.onCallBack,  required this.btnStyle});

  @override
  Widget build(BuildContext context) {
    return 
      TextButton(
        onPressed: onCallBack,
        style: btnStyle,
        child: Text(btnText, style: TextStyle(fontSize: 20, color: Colors.white)),
      );
      
  }
}