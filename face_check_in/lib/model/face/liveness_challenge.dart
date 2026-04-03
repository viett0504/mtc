import 'dart:io';
import 'dart:math' as math;

enum LivenessAction { blinkOnly, turnLeft, turnRight }

class LivenessChallenge {
  final LivenessAction action;
  final String instruction;

  LivenessChallenge(this.action, this.instruction);

  // Danh sách hành động chưa dùng (static để giữ giữa các lần gọi)
  static List<LivenessAction> _availableActions = [];
  static LivenessAction? _lastUsedAction;

  static LivenessChallenge random() {
    // Nếu hết hành động hoặc chưa khởi tạo → reset deck
    if (_availableActions.isEmpty) {
      _availableActions = [LivenessAction.blinkOnly, LivenessAction.turnLeft, LivenessAction.turnRight];
      // Shuffle để random thứ tự
      _availableActions.shuffle(math.Random());
    }

    // Lấy hành động đầu tiên trong deck
    final selected = _availableActions.removeAt(0);
    _lastUsedAction = selected;
    if (selected == LivenessAction.blinkOnly) {
      return LivenessChallenge(selected, 'Chớp mắt 1 lần');
    }
    if (Platform.isAndroid) {
      return selected == LivenessAction.turnLeft
          ? LivenessChallenge(selected, 'Hơi quay mặt qua PHẢI')
          : LivenessChallenge(selected, 'Hơi quay mặt qua TRÁI');
    } else {
      return selected == LivenessAction.turnLeft
          ? LivenessChallenge(selected, 'Hơi quay mặt qua TRÁI')
          : LivenessChallenge(selected, 'Hơi quay mặt qua PHẢI');
    }
  }

  // Hàm debug để xem trạng thái hiện tại
  static String getDebugInfo() {
    return 'Hành động cuối: $_lastUsedAction | Còn lại: $_availableActions';
  }

  // Reset thủ công nếu cần (ví dụ khi người dùng thoát app)
  static void resetDeck() {
    _availableActions.clear();
    _lastUsedAction = null;
  }
}
