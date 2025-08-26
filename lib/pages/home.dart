import 'package:flutter/material.dart';
import 'package:qr_app/pages/gqr.dart';
import 'package:qr_app/pages/qr.dart';
import 'package:qr_app/pages/test.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 50,
        centerTitle: true,
        title: const Text(
          'Just Scan',
          style: TextStyle(fontSize: 30, color: Colors.black),
        ),
        backgroundColor: Colors.red,
      ),
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: ListView(
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
                color: Colors.red),
            child: Image.asset('assets/images/q.png'),
            //   child: ListTile(
            //     // title: Text(
            //     //   'Just Scan',
            //     //   style: TextStyle(fontSize: 35, color: Colors.black),
            //     // ),
            //     // subtitle: Text('Scan & Genarate',
            //     //     style: TextStyle(fontSize: 20, color: Colors.black)),
            //     trailing: Container(
            //       child: Icon(
            //         Icons.qr_code_scanner_sharp,
            //         size: 100,
            //         color: Colors.black,
            //       ),
            //     ),
            //   ),
          ),
          SizedBox(
            height: 10,
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            padding: EdgeInsets.all(10),
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                      context, MaterialPageRoute(builder: (context) => Qr()));
                },
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: const Color.fromARGB(255, 255, 255, 255),
                      boxShadow: [
                        BoxShadow(
                            offset: Offset(0, 5),
                            color: Colors.black,
                            spreadRadius: 0,
                            blurRadius: 5)
                      ]),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 255, 255, 255),
                            shape: BoxShape.circle),
                        child: Icon(
                          Icons.qr_code_scanner,
                          size: 100,
                          color: Colors.red,
                        ),
                      ),
                      SizedBox(
                        height: 3,
                      ),
                      Text(
                        'Scan QR',
                        style: TextStyle(fontSize: 20),
                      )
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                      context, MaterialPageRoute(builder: (context) => GQr()));
                },
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: const Color.fromARGB(255, 255, 255, 255),
                      boxShadow: [
                        BoxShadow(
                            offset: Offset(0, 5),
                            color: Colors.black,
                            spreadRadius: 0,
                            blurRadius: 5)
                      ]),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 255, 255, 255),
                            shape: BoxShape.circle),
                        child: Icon(
                          Icons.qr_code_2_rounded,
                          size: 100,
                          color: Colors.red,
                        ),
                      ),
                      SizedBox(
                        height: 3,
                      ),
                      Text(
                        'Genarate QR',
                        style: TextStyle(fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 100,
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Container(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    "Scan",
                    style: TextStyle(
                        fontSize: 25,
                        color: const Color.fromARGB(255, 206, 206, 206)),
                  ),
                ),
                Container(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    "& Genarate Qr",
                    style: TextStyle(
                      fontSize: 25,
                      color: const Color.fromARGB(255, 206, 206, 206),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 50,
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Container(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    "App by",
                    style: TextStyle(
                        fontSize: 20,
                        color: const Color.fromARGB(255, 206, 206, 206)),
                  ),
                ),
                Container(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    "Adarsh Sharma",
                    style: TextStyle(
                        fontSize: 30,
                        color: const Color.fromARGB(255, 206, 206, 206),
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
