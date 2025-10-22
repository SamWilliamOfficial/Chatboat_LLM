import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


class ChatbotPage extends StatefulWidget {
   ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  var messages = [
    {"role":"user", "content":"Hello"},
    {"role":"assistant", "content":"How can i help you?"},
  ];

  TextEditingController userController = TextEditingController();
  ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      appBar: AppBar(
        title: Text("DMW Chatbot",
        style: TextStyle(color: Theme.of(context).indicatorColor),
        ),
        backgroundColor: Theme.of(context).primaryColor,
      actions: [
        IconButton(onPressed: (){
          Navigator.of(context).pop();
          Navigator.pushNamed(context, "/");
        }, icon: Icon(Icons.logout,
        color: Theme.of(context).indicatorColor,))
      ],
      ),
      body: Column(
        children: [
          Expanded(
              child: ListView.builder(
                controller: scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index){
                    return Column(
                      children: [
                        Row(
                          children: [
                            messages[index]['role']=='user'
                                ? SizedBox(width: 80,)
                                : SizedBox(width: 0,),
                            Expanded(
                              child: Card.outlined(
                                margin: EdgeInsets.all(6),
                                color: messages[index]['role'] =='user'
                                    ? Color.fromARGB(30, 0, 255, 0)
                                    : Colors.white,
                                child: ListTile(
                                  title: Text("${messages[index]["content"]}"),
                                ),
                              ),
                            ),
                            messages[index]['role']=='assistant'
                                ? SizedBox(width: 80,)
                                : SizedBox(width: 0,),
                          ],
                        ),
                        Divider()
                      ],
                    );
                  },
              )
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: userController,
                    decoration: InputDecoration(
                        hintText: "Write a message ",
                        suffixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                                width: 1,
                                color: Theme.of(context).primaryColor
                            )
                        )
                    ),
                  ),
                ),
                IconButton(onPressed: (){
                  String question = userController.text;
                  print("********************************************* "+ question);
                  //Uri uri = Uri.https("api.openai.com","/v1/chat/completions");
                  Uri uri = Uri.parse("http://192.168.1.149:11500/api/chat");
                  var headers = {
                    "Content-Type":"application/json",
                    //"Authorization": "Bearer "
                  };
                  messages.add( {"role": "user","content" : question});
                  var body = {
                    //"model": "gpt-4o", "messages": messages // Chatgpt model
                    "model": "llama3.2", "messages": messages
                  };
                  // http.post(uri,headers: headers, body: json.encode(body))
                  // .then((resp) {
                  //   print("11111111111111111111111111111111111 :" + resp.body);
                  //   var aiResponse = json.decode(resp.body);
                  //   print("222222222222222222222222222222 "+ aiResponse);
                  //   String answer = aiResponse['choices'][0]['message']['content'];
                  //   print("################################# "+ answer);
                  //   setState(() {
                  //     messages.add({"role":"user", "content" : question});
                  //     messages.add({"role":"assistant", "content" : answer});
                  //       scrollController.jumpTo(
                  //         scrollController.position.maxScrollExtent + 800);
                  //
                  //   });
                  //   userController.text="";
                  // }).catchError((err){
                  //   print("-----------------------------------");
                  //     print(err);
                  //   print("-----------------------------------");
                  // });


                  http.post(uri, headers: headers, body: json.encode(body)).then((resp) {
                    print("Réponse brute : ${resp.body}");

                    // Diviser chaque ligne de JSON
                    final lines = resp.body.trim().split('\n');

                    String fullResponse = "";

                    for (String line in lines) {
                      try {
                        final jsonLine = json.decode(line);
                        final part = jsonLine['message']['content'];
                        fullResponse += part;
                      } catch (e) {
                        print("Erreur lors du décodage d'une ligne : $e");
                      }
                    }

                    setState(() {
                      messages.add({"role": "user", "content": question});
                      messages.add({"role": "assistant", "content": fullResponse});
                      scrollController.jumpTo(
                          scrollController.position.maxScrollExtent + 800);
                    });

                    userController.text = "";
                  }).catchError((err) {
                    print("Erreur lors de l'envoi : $err");
                  });





                },
                    icon: Icon(Icons.send))
              ],
            ),
          ),
        ],
      ),
    );
  }
}