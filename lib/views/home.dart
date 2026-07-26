import 'package:flutter/material.dart';
import 'package:anagrgame/views/game_screen.dart';


class HomeScreen extends StatelessWidget {

  const HomeScreen({super.key});


  @override
  Widget build(BuildContext context) {


    return Scaffold(

      backgroundColor: const Color(0xFF080808),


      body: Container(

        decoration: const BoxDecoration(

          gradient: LinearGradient(

            colors: [

              Color(0xFF080808),
              Color(0xFF1A1A1A),

            ],

            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,

          ),

        ),


        child: SafeArea(

          child: Padding(

            padding: const EdgeInsets.all(20),


            child: Column(

              children: [


                // HEADER JOUEUR

                Row(

                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,


                  children: [


                    profileCard(),


                    coinCard(),


                  ],

                ),



                const SizedBox(height:35),



                // LOGO


                Container(

                  padding:
                  const EdgeInsets.all(25),


                  decoration: BoxDecoration(

                    shape: BoxShape.circle,


                    gradient:
                    const LinearGradient(

                      colors: [

                        Colors.orange,
                        Colors.deepOrange,

                      ],

                    ),


                    boxShadow: [

                      BoxShadow(

                        color:
                        Colors.orange.withOpacity(0.5),

                        blurRadius:35,

                        spreadRadius:5,

                      )

                    ],


                  ),


                  child: const Icon(

                    Icons.extension,

                    size:80,

                    color:Colors.black,

                  ),


                ),



                const SizedBox(height:20),



                const Text(

                  "ANAGGAME",

                  style: TextStyle(

                    color:Colors.orange,

                    fontSize:42,

                    fontWeight:FontWeight.w900,

                    letterSpacing:3,

                  ),

                ),



                const SizedBox(height:8),



                const Text(

                  "Mélange les lettres\ntrouve le mot",

                  textAlign:TextAlign.center,

                  style:TextStyle(

                    color:Colors.white70,

                    fontSize:17,

                  ),

                ),



                const SizedBox(height:35),



                // PROGRESSION


                Container(

                  padding:
                  const EdgeInsets.all(20),


                  decoration: BoxDecoration(

                    color:
                    Colors.white.withOpacity(0.05),


                    borderRadius:
                    BorderRadius.circular(20),


                    border: Border.all(

                      color:
                      Colors.orange.withOpacity(0.3),

                    ),

                  ),


                  child: Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.start,


                    children: [


                      const Text(

                        "Niveau actuel",

                        style:TextStyle(

                          color:
                          Colors.white70,

                        ),

                      ),


                      const SizedBox(height:8),


                      const Text(

                        "Niveau 1",

                        style:TextStyle(

                          color:Colors.orange,

                          fontSize:24,

                          fontWeight:
                          FontWeight.bold,

                        ),

                      ),



                      const SizedBox(height:15),



                      ClipRRect(

                        borderRadius:
                        BorderRadius.circular(20),


                        child:
                        LinearProgressIndicator(

                          value:0.05,


                          minHeight:10,


                          backgroundColor:
                          Colors.black,


                          color:
                          Colors.orange,

                        ),

                      ),



                      const SizedBox(height:8),



                      const Text(

                        "5% terminé",

                        style:TextStyle(

                          color:
                          Colors.white54,

                        ),

                      )


                    ],


                  ),


                ),



                const SizedBox(height:25),



                // STATISTIQUES


                Row(

                  children: [


                    Expanded(

                      child:
                      statCard(

                        "⭐",

                        "Meilleur Score",

                        "0",

                      ),

                    ),


                    const SizedBox(width:15),


                    Expanded(

                      child:
                      statCard(

                        "🏆",

                        "Dernier Score",

                        "0",

                      ),

                    ),


                  ],

                ),



                const Spacer(),



                // BOUTON JOUER


                GestureDetector(

                  onTap:(){


                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder:(context)
                        => const GameScreen(),

                      ),

                    );


                  },


                  child: Container(

                    width:
                    double.infinity,


                    padding:
                    const EdgeInsets.symmetric(
                        vertical:20
                    ),


                    decoration:
                    BoxDecoration(


                      gradient:
                      const LinearGradient(

                        colors:[

                          Colors.orange,

                          Colors.amber,

                        ],

                      ),


                      borderRadius:
                      BorderRadius.circular(25),


                      boxShadow:[

                        BoxShadow(

                          color:
                          Colors.orange.withOpacity(0.5),

                          blurRadius:25,

                          offset:
                          const Offset(0,10),

                        )

                      ],

                    ),


                    child:
                    const Row(

                      mainAxisAlignment:
                      MainAxisAlignment.center,


                      children:[


                        Icon(

                          Icons.play_arrow,

                          size:35,

                          color:
                          Colors.black,

                        ),


                        SizedBox(width:10),


                        Text(

                          "COMMENCER",

                          style:TextStyle(

                            color:
                            Colors.black,

                            fontSize:22,

                            fontWeight:
                            FontWeight.bold,

                          ),

                        )


                      ],

                    ),


                  ),


                ),



                const SizedBox(height:20),



                // MENU


                Row(

                  children:[


                    Expanded(

                      child:
                      menuButton(

                        Icons.layers,

                        "Niveaux",

                      ),

                    ),


                    const SizedBox(width:15),


                    Expanded(

                      child:
                      menuButton(

                        Icons.settings,

                        "Options",

                      ),

                    ),


                  ],

                ),


              ],


            ),

          ),

        ),

      ),

    );


  }





  Widget profileCard(){

    return Container(

      padding:
      const EdgeInsets.all(10),


      decoration:
      BoxDecoration(

        color:Colors.white10,

        borderRadius:
        BorderRadius.circular(15),

      ),


      child:
      const Row(

        children:[

          Icon(
              Icons.person,
              color:Colors.orange
          ),

          SizedBox(width:8),

          Text(

            "Joueur",

            style:
            TextStyle(
                color:Colors.white
            ),

          )

        ],

      ),

    );

  }





  Widget coinCard(){

    return Container(

      padding:
      const EdgeInsets.all(10),


      decoration:
      BoxDecoration(

        color:Colors.white10,

        borderRadius:
        BorderRadius.circular(15),

      ),


      child:
      const Row(

        children:[

          Text(
            "🪙",
          ),

          SizedBox(width:8),

          Text(

            "100",

            style:
            TextStyle(
                color:Colors.white
            ),

          )

        ],

      ),

    );

  }






  Widget statCard(

      String icon,

      String title,

      String value

      ){

    return Container(

      padding:
      const EdgeInsets.all(15),


      decoration:
      BoxDecoration(

        color:Colors.white10,

        borderRadius:
        BorderRadius.circular(18),

      ),


      child:Column(

        children:[

          Text(
              icon,
              //fontSize:25
          ),


          Text(

            title,

            style:
            const TextStyle(

              color:
              Colors.white54,

            ),

          ),


          Text(

            value,

            style:
            const TextStyle(

              color:
              Colors.orange,

              fontSize:22,

              fontWeight:
              FontWeight.bold,

            ),

          )


        ],

      ),

    );


  }





  Widget menuButton(

      IconData icon,

      String text

      ){

    return Container(

      padding:
      const EdgeInsets.all(15),


      decoration:
      BoxDecoration(

        color:
        Colors.white10,

        borderRadius:
        BorderRadius.circular(15),

        border:
        Border.all(

          color:
          Colors.orange.withOpacity(0.3),

        ),

      ),


      child:Column(

        children:[

          Icon(
              icon,
              color:Colors.orange
          ),


          const SizedBox(height:5),


          Text(

            text,

            style:
            const TextStyle(

              color:Colors.white,

            ),

          )

        ],

      ),

    );


  }


}