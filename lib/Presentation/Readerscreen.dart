import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:readerapp/Core/CommonWidgets/CustomButton.dart';
import 'package:readerapp/Core/Theme/Texttheme.dart';
import 'package:readerapp/Presentation/Videoplayer.dart';

class ReaderHome extends StatefulWidget {
  @override
  State<ReaderHome> createState() => _ReaderHomeState();
}

class _ReaderHomeState extends State<ReaderHome> {
  Map<String, dynamic>? pageData;
  List<Map<String, dynamic>> displayedWidgets = [];

  late Size size;

  // ---------------- Load JSON ----------------
  Future<void> loadJson() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null && result.files.single.bytes != null) {
      Uint8List fileBytes = result.files.single.bytes!;
      String content = utf8.decode(fileBytes);
      setState(() {
        pageData = json.decode(content);
        displayedWidgets = [];
      });
    }
  }

  // ---------------- Build Widget ----------------
  Widget buildWidget(Map w) {
    double x = (w["x"] ?? 0).toDouble();
    double y = (w["y"] ?? 0).toDouble();

    switch (w["type"]) {
      case "Text":
        return Positioned(
          left: x,
          top: y,
          child: Text(
            w["props"]["text"],
            style: TextStyle(
              fontSize: (w["props"]["fontSize"] ?? 16).toDouble(),
              color: Colors.black,
            ),
          ),
        );

      case "Image":
        return Positioned(
          left: x,
          top: y,
          child: Image.network(
            w["props"]["url"],
            width: size.width * 0.9,
            height: size.height * 0.3,
            fit: BoxFit.cover,
          ),
        );

      case "Video":
        return Positioned(
          left: x,
          top: y,
          child: SizedBox(
            width: size.width * 0.9,
            height: size.height * 0.3,
            child: VideoPlayerWidget(url: w["props"]["url"]),
          ),
        );

      case "LiveData":
        String fullText = w["props"]["display"] ?? "Live Data";

        String tempPrefix = "Temperature:";
        int idx = fullText.indexOf(tempPrefix);

        Widget liveWidget;

        if (idx != -1) {
          String before = fullText.substring(0, idx);
          String tempPart = fullText.substring(idx);

          liveWidget = RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: before,
                  style: const TextStyle(color: Colors.black, fontSize: 16),
                ),
                TextSpan(
                  text: tempPart,
                  style: const TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        } else {
          liveWidget = Text(fullText);
        }

        return Positioned(
          left: x,
          top: y,
          child: Container(
            width: size.width,
            padding: const EdgeInsets.all(10),
            color: Colors.white,
            child: liveWidget,
          ),
        );

      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reader App"),
        actions: [
          CustomButton(
            text: '+ Import Json',
            fontSize: 18,
            fontWeight: FontWeight.w500,
            height: size.height * 0.05,
            width: size.width * 0.4,
            backgroundColor: Colors.deepPurpleAccent,
            fontType: FontType.poppins,
            onTap: loadJson,
          ),
          SizedBox(
            width: size.width * 0.02,
          )
        ],
      ),
      body: pageData == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SupportText(
                      text: 'No JSON found import here',
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.black54,
                      fontType: FontType.poppins),
                  SizedBox(
                    height: size.height * 0.02,
                  ),
                  CustomButton(
                    text: '+ Import Json',
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    height: size.height * 0.05,
                    width: size.width * 0.4,
                    backgroundColor: Colors.deepPurpleAccent,
                    fontType: FontType.poppins,
                    onTap: loadJson,
                  ),
                ],
              ),
            )
          : Center(
              child: SingleChildScrollView(
                child: Container(
                  width: (pageData!["pageWidth"]).toDouble(),
                  height: (pageData!["pageHeight"]).toDouble(),
                  color: Colors.grey[200],
                  child: Stack(
                    children: [
                      ...List.generate(
                        (pageData!["widgets"] as List).length,
                        (i) => buildWidget(pageData!["widgets"][i]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
