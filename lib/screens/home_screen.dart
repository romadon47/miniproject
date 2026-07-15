import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:my_app/models/activity_model.dart';
import 'package:my_app/utils/app_api.dart';
import 'package:my_app/widgets/activity_list_widget.dart';
import 'package:my_app/widgets/kcal_summary_widget.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ActivityModel> activityModelStore = [];

  void _fetchData() async {
    var response = await AppAPI.get("/activities/get_all_by_user");
    Map<String, dynamic> json = jsonDecode(response.body);
    ActivityResponse activityResponse = ActivityResponse.fromJson(json);

    setState(() {
      activityModelStore = activityResponse.data;
    });
  }

  @override
  void initState() {
    _fetchData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Home Screen"),
      ), // AppBar
      body: Column(
        children: [
          KCalSummary(activityModelStore: activityModelStore),
          ActivityListWidget(activityModelStore: activityModelStore),
        ],
      ), // Column
    ); // Scaffold
  }
}



