import 'package:material_ui/material_ui.dart';
import 'package:frontal/features/chat/chat_models.dart';

class ChatController extends ChangeNotifier {
  ChatController() {
    final blank = ChatThread(
      id: 'open',
      title: 'New chat',
      updatedAt: DateTime.now(),
    );
    _threads = [blank, ..._seed()];
    _activeId = blank.id;
  }

  late List<ChatThread> _threads;
  late String _activeId;
  InferenceMode _mode = InferenceMode.cloud;
  bool _localSession = false;
  bool _modelInstalled = false;
  bool _typing = false;
  int _seq = 100;
  int _navGeneration = 0;
  String? _editingMessageId;
  bool _disposed = false;

  int get navGeneration => _navGeneration;
  String? get editingMessageId => _editingMessageId;

  List<ChatThread> get threads => List<ChatThread>.unmodifiable(_threads);
  String get activeId => _activeId;
  InferenceMode get mode => _mode;
  bool get localSession => _localSession;
  bool get modelInstalled => _modelInstalled;
  bool get typing => _typing;

  ChatThread get active {
    return _threads.firstWhere(
      (thread) => thread.id == _activeId,
      orElse: () => _threads.first,
    );
  }

  List<ChatThread> filtered(String query) {
    final cloud = _threads.where((thread) => !thread.isLocal);
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return cloud.toList(growable: false);
    }
    return cloud
        .where((thread) => thread.title.toLowerCase().contains(q))
        .toList(growable: false);
  }

  void setModelInstalled(bool installed) {
    if (_modelInstalled == installed) {
      return;
    }
    _modelInstalled = installed;
    notifyListeners();
  }

  void renameThread(String id, String raw) {
    final title = raw.trim();
    if (title.isEmpty) {
      return;
    }
    final thread = _threads.cast<ChatThread?>().firstWhere(
      (item) => item!.id == id,
      orElse: () => null,
    );
    if (thread == null || thread.title == title) {
      return;
    }
    thread.title = title;
    notifyListeners();
  }

  void deleteThread(String id) {
    final exists = _threads.any((item) => item.id == id && !item.isLocal);
    if (!exists) {
      return;
    }
    _threads = _threads.where((item) => item.id != id).toList(growable: false);
    if (_activeId == id) {
      final cloud = _threads.where((item) => !item.isLocal).toList();
      if (cloud.isEmpty) {
        final blank = ChatThread(
          id: 't${_seq++}',
          title: 'New chat',
          updatedAt: DateTime.now(),
        );
        _threads = [blank, ..._threads];
        _activeId = blank.id;
      } else {
        _activeId = cloud.first.id;
      }
      _localSession = false;
      _mode = InferenceMode.cloud;
      _navGeneration++;
    }
    notifyListeners();
  }

  void select(String id) {
    if (_activeId == id) {
      return;
    }
    final thread = _threads.firstWhere((item) => item.id == id);
    if (_localSession && !thread.isLocal) {
      _localSession = false;
      _mode = InferenceMode.cloud;
    }
    _activeId = id;
    _editingMessageId = null;
    _navGeneration++;
    notifyListeners();
  }

  void setMode(InferenceMode mode) {
    if (mode == InferenceMode.cloud && _localSession) {
      exitLocalSession();
      return;
    }
    if (_mode == mode) {
      return;
    }
    _mode = mode;
    notifyListeners();
  }

  void toggleLocalSession() {
    if (_localSession) {
      exitLocalSession();
    } else {
      enterLocalSession();
    }
  }

  void enterLocalSession() {
    _mode = InferenceMode.local;
    _localSession = true;
    final id = 'local-${_seq++}';
    final thread = ChatThread(
      id: id,
      title: 'Local',
      updatedAt: DateTime.now(),
      isLocal: true,
    );
    _threads = [thread, ..._threads];
    _activeId = id;
    _editingMessageId = null;
    _navGeneration++;
    notifyListeners();
  }

  void exitLocalSession() {
    _editingMessageId = null;
    _localSession = false;
    _mode = InferenceMode.cloud;
    final resume = _threads.firstWhere(
      (thread) => !thread.isLocal && thread.id == 'open',
      orElse: () => _threads.firstWhere((thread) => !thread.isLocal),
    );
    _activeId = resume.id;
    _navGeneration++;
    notifyListeners();
  }

  ChatThread? _blankCloudThread() {
    for (final thread in _threads) {
      if (!thread.isLocal && thread.messages.isEmpty) {
        return thread;
      }
    }
    return null;
  }

  void newChat() {
    _editingMessageId = null;
    _localSession = false;
    _mode = InferenceMode.cloud;
    final blank = _blankCloudThread();
    if (blank != null) {
      _activeId = blank.id;
    } else {
      final id = 't${_seq++}';
      final thread = ChatThread(
        id: id,
        title: 'New chat',
        updatedAt: DateTime.now(),
      );
      _threads = [thread, ..._threads];
      _activeId = id;
    }
    _navGeneration++;
    notifyListeners();
  }

  int? _indexOfMessage(ChatThread thread, String messageId) {
    final index = thread.messages.indexWhere((item) => item.id == messageId);
    if (index < 0) {
      return null;
    }
    return index;
  }

  List<ChatMessage> _cloneMessages(List<ChatMessage> source) {
    return [
      for (final message in source)
        ChatMessage(
          id: 'm${_seq++}',
          role: message.role,
          body: message.body,
          sentAt: message.sentAt,
        ),
    ];
  }

  bool beginEditUserMessage(String messageId) {
    if (_typing || _editingMessageId != null) {
      return false;
    }
    final thread = active;
    final index = _indexOfMessage(thread, messageId);
    if (index == null || thread.messages[index].role != ChatRole.user) {
      return false;
    }
    _editingMessageId = messageId;
    notifyListeners();
    return true;
  }

  Future<void> commitEdit(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _typing || _editingMessageId == null) {
      return;
    }
    await _commitEdit(text);
  }

  void cancelEdit() {
    if (_editingMessageId == null) {
      return;
    }
    _editingMessageId = null;
    notifyListeners();
  }

  Future<void> retryAssistant(String assistantMessageId) async {
    if (_typing) {
      return;
    }
    final thread = active;
    final index = _indexOfMessage(thread, assistantMessageId);
    if (index == null || thread.messages[index].role != ChatRole.assistant) {
      return;
    }
    final userIndex = index - 1;
    if (userIndex < 0 || thread.messages[userIndex].role != ChatRole.user) {
      return;
    }
    final userText = thread.messages[userIndex].body;
    thread.messages.removeRange(index, thread.messages.length);
    thread.updatedAt = DateTime.now();
    await _appendAssistantReply(thread, userText);
  }

  void branchFromAssistant(String assistantMessageId) {
    if (_typing) {
      return;
    }
    final thread = active;
    final index = _indexOfMessage(thread, assistantMessageId);
    if (index == null || thread.messages[index].role != ChatRole.assistant) {
      return;
    }
    final slice = _cloneMessages(thread.messages.sublist(0, index + 1));
    final id = 't${_seq++}';
    final branch = ChatThread(
      id: id,
      title: _branchTitle(thread.title, slice),
      updatedAt: DateTime.now(),
      messages: slice,
      isLocal: thread.isLocal,
    );
    _threads = [branch, ..._threads];
    _activeId = id;
    _localSession = thread.isLocal;
    _mode = thread.isLocal ? InferenceMode.local : InferenceMode.cloud;
    _navGeneration++;
    notifyListeners();
  }

  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _typing) {
      return;
    }
    final thread = active;
    final now = DateTime.now();
    thread.messages.add(
      ChatMessage(
        id: 'm${_seq++}',
        role: ChatRole.user,
        body: text,
        sentAt: now,
      ),
    );
    if (thread.title == 'New chat') {
      thread.title = _titleFrom(text);
    }
    thread.updatedAt = now;
    _threads = [thread, ..._threads.where((item) => item.id != thread.id)];
    await _appendAssistantReply(thread, text);
  }

  Future<void> _commitEdit(String text) async {
    final editId = _editingMessageId;
    _editingMessageId = null;
    if (editId == null) {
      return;
    }
    final thread = active;
    final index = _indexOfMessage(thread, editId);
    if (index == null || thread.messages[index].role != ChatRole.user) {
      return;
    }
    final now = DateTime.now();
    final prior = thread.messages[index];
    thread.messages[index] = ChatMessage(
      id: prior.id,
      role: ChatRole.user,
      body: text,
      sentAt: now,
    );
    if (index == 0) {
      thread.title = _titleFrom(text);
    }
    if (thread.messages.length > index + 1) {
      thread.messages.removeRange(index + 1, thread.messages.length);
    }
    thread.updatedAt = now;
    _threads = [thread, ..._threads.where((item) => item.id != thread.id)];
    notifyListeners();
    await _appendAssistantReply(thread, text);
  }

  Future<void> _appendAssistantReply(ChatThread thread, String userText) async {
    _typing = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 720));
    if (_disposed) {
      return;
    }
    thread.messages.add(
      ChatMessage(
        id: 'm${_seq++}',
        role: ChatRole.assistant,
        body: _stubReply(userText, _mode),
        sentAt: DateTime.now(),
      ),
    );
    thread.updatedAt = DateTime.now();
    _typing = false;
    notifyListeners();
  }

  String _branchTitle(String sourceTitle, List<ChatMessage> messages) {
    ChatMessage? user;
    for (final message in messages) {
      if (message.role == ChatRole.user) {
        user = message;
        break;
      }
    }
    if (user == null) {
      return 'New chat';
    }
    final stem = _titleFrom(user.body);
    if (sourceTitle.endsWith(' — branch')) {
      return sourceTitle;
    }
    return '$stem — branch';
  }

  String _titleFrom(String text) {
    final compact = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (compact.length <= 48) {
      return compact;
    }
    return '${compact.substring(0, 48).trimRight()}…';
  }

  String _stubReply(String text, InferenceMode mode) {
    final roman = RegExp(
      r'\b(hai|hain|karo|kya|nahi|nahin|mein|mujhe|wala|wali|ka|ki|ke)\b',
      caseSensitive: false,
    ).hasMatch(text);
    if (mode == InferenceMode.local) {
      if (!_modelInstalled) {
        if (roman) {
          return 'Pehle offline model install karo. Tab jawab sirf is device par banenge.';
        }
        return 'Install the offline model first. Then answers run only on this device.';
      }
      if (roman) {
        return 'Yeh local preview hai. Jawab cloud par nahi jata — sirf is device par.';
      }
      return 'This is a local preview. Nothing leaves this device.';
    }
    if (roman) {
      return 'Yeh preview hai. Asli AI abhi connected nahi.';
    }
    return 'This is a preview. The real AI is not connected yet.';
  }

  List<ChatThread> _seed() {
    final now = DateTime.now();
    return [
      ChatThread(
        id: 'chem-2019',
        title: 'past paper chem 2019 lahore board — scan crooked on q4',
        updatedAt: now.subtract(const Duration(minutes: 14)),
        messages: [
          ChatMessage(
            id: 'c1',
            role: ChatRole.user,
            body: 'Bhai yeh 2019 Lahore board chem paper ka q4 hai, scan tedha hai. Organic wala part roman urdu mein explain karo, especially the mechanism after the arrow.',
            sentAt: now.subtract(const Duration(minutes: 16)),
          ),
          ChatMessage(
            id: 'c2',
            role: ChatRole.assistant,
            body: 'Q4 nucleophilic substitution dikha raha hai. Arrow ke baad leaving group nikalta hai, carbon thora positive ho jata hai, phir nucleophile attach hota hai. Agar scan pe bond line overlap ho rahi hai to pehle molecule ko redraw karo — stereo wedges clear honi chahiye warna SN1/SN2 mix ho jata hai.',
            sentAt: now.subtract(const Duration(minutes: 14)),
          ),
        ],
      ),
      ChatThread(
        id: 'iban',
        title: 'IBAN check for tuition transfer to FAST',
        updatedAt: now.subtract(const Duration(hours: 5)),
        messages: [
          ChatMessage(
            id: 'i1',
            role: ChatRole.user,
            body: 'PK36SCBL0000001123456702 — is this a valid PK IBAN before I send October tuition?',
            sentAt: now.subtract(const Duration(hours: 5, minutes: 4)),
          ),
          ChatMessage(
            id: 'i2',
            role: ChatRole.assistant,
            body: 'Length and PK checksum look structurally fine, but this build is not calling the validator yet. Do not treat this as a live confirmation. When Pakistan tools are on, this is where the IBAN check and bank name will land.',
            sentAt: now.subtract(const Duration(hours: 5)),
          ),
        ],
      ),
      ChatThread(
        id: 'maxwell',
        title: 'Roman Urdu mein Maxwell last part',
        updatedAt: now.subtract(const Duration(days: 1, hours: 3)),
        messages: [
          ChatMessage(
            id: 'm1',
            role: ChatRole.user,
            body: 'Kal lecture ke last 12 minute, displacement current wali equation. Roman Urdu mein, short.',
            sentAt: now.subtract(const Duration(days: 1, hours: 3)),
          ),
          ChatMessage(
            id: 'm2',
            role: ChatRole.assistant,
            body: 'Ampere-Maxwell kehta hai ke magnetic field sirf current se nahi, changing electric field se bhi banti hai. J_d = ε₀ dΦ_E / dt. Vacuum mein current na ho phir bhi changing E, B produce karta hai — yahi Maxwell ka extra term hai.',
            sentAt: now.subtract(
              const Duration(days: 1, hours: 2, minutes: 58),
            ),
          ),
        ],
      ),
      ChatThread(
        id: 'notes-long',
        title: 'Summarise Dr. Naveed’s 47-page civil procedure notes, especially res judicata vs res sub judice and the messy table on page 31',
        updatedAt: now.subtract(const Duration(days: 4)),
        messages: [
          ChatMessage(
            id: 'n1',
            role: ChatRole.user,
            body: 'Notes PDF is 47 pages. I only need res judicata vs res sub judice and whatever that table on page 31 was trying to say — the scan cut the last column.',
            sentAt: now.subtract(const Duration(days: 4)),
          ),
        ],
      ),
    ];
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class ChatScope extends InheritedNotifier<ChatController> {
  const ChatScope({
    super.key,
    required ChatController controller,
    required super.child,
  }) : super(notifier: controller);

  static ChatController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ChatScope>();
    return scope!.notifier!;
  }
}
