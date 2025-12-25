import 'package:flutter/material.dart';

class Test extends StatefulWidget {
  const Test({super.key});

  @override
  State<Test> createState() => _TestState();
}

class _TestState extends State<Test> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('TEST')),
      body: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                showModalBottomSheet(
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  context: context,
                  builder: (context) {
                    return Stack(
                      children: [


                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(color: Colors.transparent),
                        ),


                        DraggableScrollableSheet(
                          initialChildSize: 0.7,
                          minChildSize: 0.3,
                          maxChildSize: 0.9,
                          builder: (_, controller) {
                            return Container(
                              color: Colors.red,

                              child: ListView(
                                controller: controller,
                                children: [
                                  Text(
                                    'asasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaasasdadsdálkdalkjdlakjdlkạklaaaaaaaaaaaaaâkaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaav',
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                );
              },
              child: Text('Show modal bottom sheet'),
            ),
          ],
        ),
      ),
    );
  }
}



