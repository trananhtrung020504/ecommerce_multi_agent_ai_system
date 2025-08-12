import 'package:flutter/material.dart';

class StepperCustom extends StatelessWidget {
  final bool isDark;
  final int currentStepper;
  const StepperCustom({super.key, required this.currentStepper,required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: SizedBox(
        height: 120,
        child: Stepper(
          controlsBuilder: (context,details){
            return SizedBox.shrink();
          },
          physics: NeverScrollableScrollPhysics(),
          elevation: 5,
          currentStep: currentStepper,
          type: StepperType.horizontal,
          stepIconBuilder: (idx, state) {












            return Container(
              decoration: BoxDecoration(
                color: currentStepper >= idx ? Colors.pink : isDark ? Colors.white : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: currentStepper == idx ? Colors.transparent : isDark ? Colors.transparent : Colors.grey.shade400
                )
              ),
              child: Center(
                child: Text(
                  '${idx + 1}',
                  style: TextStyle(color:  currentStepper >= idx ? Colors.white : isDark ? Colors.black : Colors.black, fontSize: 12),
                ),
              ),
            );
          },

          steps: [
            Step(
              title: SizedBox.shrink(),
              content: SizedBox.shrink(),
              state: StepState.complete,
              label: Text('Giỏ hàng', style: TextStyle(fontSize: 11)),
              isActive: currentStepper == 0,
              stepStyle: StepStyle(
                color: Colors.white,
                connectorThickness: 2,
                connectorColor: Colors.pink,
              ),
            ),
            Step(
              title: SizedBox.shrink(),
              content: SizedBox.shrink(),
              label: Text('Xác nhận', style: TextStyle(fontSize: 11)),
              isActive: currentStepper == 0,
              stepStyle: StepStyle(
                color: Colors.white,
                connectorColor: Colors.pink,
              ),
            ),
            Step(
              title: SizedBox.shrink(),
              content: SizedBox.shrink(),
              label: Text('Hoàn tất', style: TextStyle(fontSize: 11)),
              isActive: currentStepper == 0,
              stepStyle: StepStyle(
                color: Colors.white,
                connectorColor: Colors.pink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

