import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

enum LessonStatus { completed, current, locked }

/// Static definition of a learning unit (skill, look).
class LessonUnit {
  const LessonUnit({
    required this.skillId,
    required this.name,
    required this.description,
    required this.color,
    required this.edgeColor,
    required this.icon,
  });

  /// Skill id used for skill XP and game routing.
  final String skillId;
  final String name;
  final String description;
  final Color color;
  final Color edgeColor;
  final IconData icon;
}

const kUnits = <LessonUnit>[
  LessonUnit(
    skillId: 'logic',
    name: 'Logic',
    description: 'Master sequences and visual logic!',
    color: AppColors.primary,
    edgeColor: AppColors.primaryDark,
    icon: Icons.psychology_rounded,
  ),
  LessonUnit(
    skillId: 'memory',
    name: 'Memory',
    description: 'Train your brain to remember more!',
    color: AppColors.skyBlue,
    edgeColor: AppColors.skyBlueDark,
    icon: Icons.extension_rounded,
  ),
  LessonUnit(
    skillId: 'focus',
    name: 'Focus',
    description: 'Sharpen your attention like a laser!',
    color: AppColors.green,
    edgeColor: AppColors.greenDark,
    icon: Icons.center_focus_strong_rounded,
  ),
  LessonUnit(
    skillId: 'math',
    name: 'Math',
    description: 'Crunch numbers and crack puzzles!',
    color: AppColors.amber,
    edgeColor: AppColors.amberDark,
    icon: Icons.calculate_rounded,
  ),
];

LessonUnit unitBySkillId(String skillId) =>
    kUnits.firstWhere((u) => u.skillId == skillId);

/// A themed world: 4 units × (5 lessons + 1 boss) = 24 nodes.
/// Same skills every world — the difficulty tier rises.
class WorldDef {
  const WorldDef({
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.color,
    required this.edgeColor,
  });

  final String name;
  final String emoji;
  final String tagline;
  final Color color;
  final Color edgeColor;
}

const kWorlds = <WorldDef>[
  WorldDef(
    name: 'Brain Base',
    emoji: '🏕️',
    tagline: 'Where every genius begins!',
    color: AppColors.primary,
    edgeColor: AppColors.primaryDark,
  ),
  WorldDef(
    name: 'Puzzle Forest',
    emoji: '🌲',
    tagline: 'Tricky trails and twisty patterns!',
    color: AppColors.green,
    edgeColor: AppColors.greenDark,
  ),
  WorldDef(
    name: 'Memory Ocean',
    emoji: '🌊',
    tagline: 'Dive deep, remember everything!',
    color: AppColors.skyBlue,
    edgeColor: AppColors.skyBlueDark,
  ),
  WorldDef(
    name: 'Sky Circuit',
    emoji: '⚡',
    tagline: 'Lightning-fast thinking up high!',
    color: AppColors.amber,
    edgeColor: AppColors.amberDark,
  ),
  WorldDef(
    name: 'Genius Galaxy',
    emoji: '🚀',
    tagline: 'Only true masterminds make it here!',
    color: AppColors.red,
    edgeColor: AppColors.redDark,
  ),
];

const kLessonsPerUnit = 5;
const kNodesPerUnit = kLessonsPerUnit + 1; // 5 lessons + boss
const kGamesPerSkill = 3;
final int kNodesPerWorld = kUnits.length * kNodesPerUnit; // 24
final int kTotalNodes = kWorlds.length * kNodesPerWorld; // 120

/// One node on the path: a lesson or a unit boss.
class PathNode {
  const PathNode({
    required this.globalIndex,
    required this.lessonIndex,
    required this.isBoss,
    required this.status,
  });

  final int globalIndex;

  /// 0-based lesson within the unit; -1 for the boss node.
  final int lessonIndex;
  final bool isBoss;
  final LessonStatus status;

  /// Which of the skill's 3 games this lesson launches.
  int get gameVariant => isBoss ? 0 : lessonIndex % kGamesPerSkill;
}

class UnitSection {
  const UnitSection({
    required this.unit,
    required this.unitIndex,
    required this.nodes,
  });

  final LessonUnit unit;
  final int unitIndex;
  final List<PathNode> nodes;

  bool get hasCurrent => nodes.any((n) => n.status == LessonStatus.current);

  PathNode? get currentNode {
    for (final n in nodes) {
      if (n.status == LessonStatus.current) return n;
    }
    return null;
  }
}

class WorldSection {
  const WorldSection({
    required this.world,
    required this.worldIndex,
    required this.units,
  });

  final WorldDef world;
  final int worldIndex;
  final List<UnitSection> units;

  int get completedCount => units
      .expand((u) => u.nodes)
      .where((n) => n.status == LessonStatus.completed)
      .length;

  int get totalCount => units.length * kNodesPerUnit;

  bool get isCompleted => completedCount == totalCount;
  bool get isActive => units.any((u) => u.hasCurrent);
  bool get isLocked => !isCompleted && !isActive;
}

/// Everything a game screen needs to launch: which game, how hard,
/// and whether it's a boss round.
class GameLaunchConfig {
  const GameLaunchConfig({
    required this.skillId,
    required this.variant,
    required this.worldTier,
    required this.isBoss,
  });

  final String skillId;
  final int variant;

  /// 0-based world index — drives game difficulty scaling.
  final int worldTier;
  final bool isBoss;
}

/// Maps the global completed-node count onto the full 5-world path.
List<WorldSection> buildWorldPath(int completedNodes) {
  final worlds = <WorldSection>[];
  var cursor = 0;
  for (var w = 0; w < kWorlds.length; w++) {
    final units = <UnitSection>[];
    for (var u = 0; u < kUnits.length; u++) {
      final nodes = <PathNode>[];
      for (var n = 0; n < kNodesPerUnit; n++) {
        final status = cursor < completedNodes
            ? LessonStatus.completed
            : cursor == completedNodes
                ? LessonStatus.current
                : LessonStatus.locked;
        nodes.add(PathNode(
          globalIndex: cursor,
          lessonIndex: n < kLessonsPerUnit ? n : -1,
          isBoss: n == kLessonsPerUnit,
          status: status,
        ));
        cursor++;
      }
      units.add(UnitSection(unit: kUnits[u], unitIndex: u, nodes: nodes));
    }
    worlds.add(WorldSection(world: kWorlds[w], worldIndex: w, units: units));
  }
  return worlds;
}
