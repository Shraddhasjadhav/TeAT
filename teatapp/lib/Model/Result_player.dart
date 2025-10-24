// ignore_for_file: non_constant_identifier_names

import 'dart:core';
import 'package:flutter/material.dart';

class Result_player_model {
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
  int? playerId;

  String? getPose_score() {
    return pose_score;
  }

  String? getrisk_score() {
    return risk_score;
  }

  String? getleft_elbo_angle() {
    return left_elbo_angle;
  }

  String? getright_knee_angle() {
    return right_knee_angle;
  }

  String? getleft_wrist_velocity() {
    return left_wrist_velocity;
  }

  String? getelbow_angle() {
    return elbow_angle;
  }

  String? getarm_straightness() {
    return arm_straightness;
  }

  String? getmin_knee_angle() {
    return min_knee_angle;
  }

  String? getmax_knee_angle() {
    return max_knee_angle;
  }

  String? getdepth_achieved() {
    return depth_achieved;
  }

  String? getmin_elbo_angle() {
    return min_elbo_angle;
  }

  String? getmax_elbo_angle() {
    return max_elbo_angle;
  }

  String? getpeak_wrist_velocity() {
    return peak_wrist_velocity;
  }

  Result_player_model({
    this.playerId,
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

  Map<String, dynamic> resultMap() {
    return {
      'pose_score': pose_score,
      'left_elbo_angle': left_elbo_angle,
      'left_wrist_velocity': left_wrist_velocity,
      'right_knee_angle': right_knee_angle,
      'risk_score': risk_score,
      'arm_straightness': arm_straightness,
      'depth_achieved': depth_achieved,
      'elbow_angle': elbow_angle,
      'max_elbo_angle': max_elbo_angle,
      'max_knee_angle': max_knee_angle,
      'min_elbo_angle': min_elbo_angle,
      'min_knee_angle': min_knee_angle,
      'peak_wrist_velocity': peak_wrist_velocity,
    };
  }
}
