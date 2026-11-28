const quizSchema = <String, dynamic>{
  'type': 'object',
  'properties': {
    'title': {'type': 'string'},
    'questions': {
      'type': 'array',
      'minItems': 3,
      'maxItems': 3,
      'items': {
        'type': 'object',
        'properties': {
          'question': {'type': 'string'},
          'answers': {
            'type': 'array',
            'minItems': 3,
            'maxItems': 3,
            'description': 'The first answer is the correct one',
            'items': {'type': 'string'},
          },
          'correctAnswerIndex': {
            'type': 'integer',
            'description': 'Always exactly 0',
          },
        },
        'required': ['question', 'answers', 'correctAnswerIndex'],
      },
    },
  },
  'required': ['title', 'questions'],
};
