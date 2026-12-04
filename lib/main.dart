import 'package:flutter/material.dart';

void main() {
  runApp(const FirstExample());
}

class FirstExample extends StatelessWidget {
  const FirstExample({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Заметки')),
        body: const FirstExampleWidget(),
      ),
    );
  }
}

class FirstExampleWidget extends StatefulWidget {
  const FirstExampleWidget({super.key});

  @override
  _FirstExampleWidgetState createState() => _FirstExampleWidgetState();
}

class _FirstExampleWidgetState extends State<FirstExampleWidget> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _items = [];
  final List<bool> _isImportant = []; 
  String _displayText = '';
  int _editingIndex = -1;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateDisplayText);
  }

  @override
  void dispose() {
    _controller.removeListener(_updateDisplayText);
    _controller.dispose();
    super.dispose();
  }

  void _updateDisplayText() {
    setState(() {
      _displayText = _controller.text;
    });
  }

  void _clearText() {
    _controller.clear();
  }

  void _showText() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Текст: $_displayText')),
    );
  }

  void _addToList() {
    if (_controller.text.isEmpty) return;
    setState(() {
      if (_editingIndex == -1) {
        _items.add(_controller.text);
        _isImportant.add(false);
      } else {
        _items[_editingIndex] = _controller.text;
        _editingIndex = -1;
      }
      _controller.clear();
    });
  }

  void _editItem(int index) {
    setState(() {
      _editingIndex = index;
      _controller.text = _items[index];
    });
  }

  void _deleteItem(int index) {
    setState(() {
      _items.removeAt(index);
      _isImportant.removeAt(index);
      if (_editingIndex == index) {
        _editingIndex = -1;
        _controller.clear();
      }
    });
  }

  void _showNoteDialog(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Просмотр заметки'),
        content: Text(_items[index], style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  void _editNoteDialog(int index) {
    final TextEditingController editController = TextEditingController(text: _items[index]);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактирование заметки'),
        content: TextField(
          controller: editController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Введите текст заметки',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _items[index] = editController.text;
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Заметка успешно обновлена')),
              );
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: 'введите текст',
            suffixIcon: IconButton(
              icon: const Icon(Icons.add),
              onPressed: _addToList,
              tooltip: 'Добавить',
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const SizedBox(width: 40),
            ElevatedButton(
              onPressed: _clearText,
              child: const Text('очистить текст'),
            ),
            const SizedBox(width: 40),
            ElevatedButton(
              onPressed: _showText,
              child: const Text('показать текст'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(children: [const SizedBox(width: 20), Text('Вы ввели: $_displayText')]),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(5),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _showNoteDialog(index),
                onDoubleTap: () {
                  setState(() {
                    _isImportant[index] = !_isImportant[index];
                  });
                },
                onLongPress: () => _editNoteDialog(index),
                onHorizontalDragEnd: (details) {
                  if (details.primaryVelocity != null) {
                    if (details.primaryVelocity! < -100) {
                      _deleteItem(index);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Заметка удалена')),
                      );
                    } else if (details.primaryVelocity! > 100) {
                      setState(() {
                        _isImportant[index] = false;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Статус важности снят')),
                      );
                    }
                  }
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: _isImportant[index] ? Colors.purple.shade100 : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    title: Text(
                      _items[index],
                      style: TextStyle(
                        fontStyle: _isImportant[index] ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _editItem(index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteItem(index),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}