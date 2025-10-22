import 'dart:core';
import 'package:flutter/material.dart';

class Result_player {
  String? pose_score;
  String? risk_score;
  String? left_elbo_angle;
  String? right_knee_angle;
  String? left_wrist_velocity;
  String? elbow_angle;
  String? arm_straightness;
  String? min_knee_angle;
  String? max_knee_angle;
  String? depth_achieved;
  String? min_elbo_angle;
  String? max_elbo_angle;
  String? peak_wrist_velocity;

  Result_player({
    this.pose_score,
    this.left_elbo_angle,
    this.left_wrist_velocity,
    this.right_knee_angle,
    this.risk_score,
    this.arm_straightness,
    this.depth_achieved,
    this.elbow_angle,
    this.max_elbo_angle,
    this.max_knee_angle,
    this.min_elbo_angle,
    this.min_knee_angle,
    this.peak_wrist_velocity,
  });
}
