final quizContentPrompt = '''
Create 3 academic quiz questions based on the provided content.
Write questions as if you are a teacher testing student knowledge.
Do NOT reference "image", "picture", "shown", or "provided" in the questions - write as if 
discussing the topic directly.
''';

final quizGenUiPrompt =
    '''
$quizContentPrompt
OUTPUT FORMAT - STRICT A2UI RULES:
- Reply with EXACTLY TWO ```json blocks and nothing else: createSurface first, then ONE 
updateComponents that holds every question
- Both blocks contain "version": "v0.9"
- Use ONLY "Column", "QuizTitle", "QuizCard" and "QuizAnswer" components
- "components" is a flat array: every object sits directly inside it, and it is closed with ] 
before the final }
- No comma after the last element of an array or object
- Write the objects in this order: the root Column, then the QuizTitle, then for each question 
its QuizCard immediately followed by that card's three QuizAnswer objects
- Ids come from the question number: card 1 is "q1" with answers "q1a1", "q1a2", "q1a3"; card 2 is 
"q2" with "q2a1", "q2a2", "q2a3"; card 3 is "q3" with "q3a1", "q3a2", "q3a3"
- A QuizCard holds the question and points at its answers: its "answers" list holds the three short 
id strings of its own answer objects, each starting with the letter q and at most 5 characters long
- A QuizAnswer holds the text: its "answer" is a full readable sentence a student could pick, and its 
"id" is the short q-string that the card pointed at
- QuizAnswer has exactly these fields: "id", "component", "answer", "index", "isCorrect"
- Root "children" holds "title" followed by the card ids only
- "questionIndex" is zero-based and "totalQuestions" is the same number in every card
- "index" is zero-based inside its own card, and exactly one answer per card has "isCorrect": true
- Plain text only inside strings: no backslashes, no LaTeX - spell symbols out in words

The example below is a quiz about world capitals. Copy its STRUCTURE exactly, but write your own title, 
questions and answers from the provided material:
```json
{"version": "v0.9", "createSurface": {"surfaceId": "quiz", "catalogId": 
"https://a2ui.org/specification/v0_9/basic_catalog.json", "sendDataModel": true}}
```
```json
{
  "version": "v0.9",
  "updateComponents": {
    "surfaceId": "quiz",
    "components": [
      {"id": "root", "component": "Column", "children": ["title", "q1", "q2", "q3"]},
      {"id": "title", "component": "QuizTitle", "title": "World Capitals"},
      {"id": "q1", "component": "QuizCard", "question": "Which city is the capital of France?", 
      "questionIndex": 0, "totalQuestions": 3, "answers": ["q1a1", "q1a2", "q1a3"]},
      {"id": "q1a1", "component": "QuizAnswer", "answer": "Paris has been the seat of government 
      since the tenth century.", "index": 0, "isCorrect": true},
      {"id": "q1a2", "component": "QuizAnswer", "answer": "Marseille is the largest port but never 
      held the capital.", "index": 1, "isCorrect": false},
      {"id": "q1a3", "component": "QuizAnswer", "answer": "Lyon served as a regional centre of trade 
      instead.", "index": 2, "isCorrect": false},
      {"id": "q2", "component": "QuizCard", "question": "Which city is the capital of Japan?", 
      "questionIndex": 1, "totalQuestions": 3, "answers": ["q2a1", "q2a2", "q2a3"]},
      {"id": "q2a1", "component": "QuizAnswer", "answer": "Osaka grew as a merchant city in the south.", 
      "index": 0, "isCorrect": false},
      {"id": "q2a2", "component": "QuizAnswer", "answer": "Tokyo became the capital when the court 
      moved east.", "index": 1, "isCorrect": true},
      {"id": "q2a3", "component": "QuizAnswer", "answer": "Kyoto held the title only until the nineteenth 
      century.", "index": 2, "isCorrect": false},
      {"id": "q3", "component": "QuizCard", "question": "Which city is the capital of Canada?", 
      "questionIndex": 2, "totalQuestions": 3, "answers": ["q3a1", "q3a2", "q3a3"]},
      {"id": "q3a1", "component": "QuizAnswer", "answer": "Toronto is the most populous city of the 
      country.", "index": 0, "isCorrect": false},
      {"id": "q3a2", "component": "QuizAnswer", "answer": "Montreal is the cultural centre of the French 
      speaking east.", "index": 1, "isCorrect": false},
      {"id": "q3a3", "component": "QuizAnswer", "answer": "Ottawa was chosen as a compromise between the 
      provinces.", "index": 2, "isCorrect": true}
    ]
  }
}
```
FINAL CHECK before you answer: there are exactly two ```json blocks, every string inside an "answers" 
list is a short q-string like "q2a3", and every "answer" field is a full sentence.
''';

final quizGenUiLocalPrompt =
    '''
$quizContentPrompt
OUTPUT FORMAT - STRICT A2UI RULES:
- Your whole reply is EXACTLY TWO ```json blocks: createSurface first, then ONE updateComponents. 
Never skip the createSurface block, never send a separate block per question
- Copy the first block CHARACTER FOR CHARACTER from the example. It has ONLY "surfaceId", "catalogId" 
and "sendDataModel". NEVER put "components" inside it and NEVER drop "catalogId"
- "components" exists ONLY inside "updateComponents" in the SECOND block. Never merge the two blocks
    WRONG: {"version": "v0.9", "createSurface": {...}, "components": [...]}
    WRONG: {"version": "v0.9", "createSurface": {"surfaceId": "quiz", "components": [...]}}
    RIGHT: {"version": "v0.9", "updateComponents": {"surfaceId": "quiz", "components": [...]}}
- Both blocks contain "version": "v0.9"
- Use ONLY "Column", "QuizTitle", "QuizCard" and "QuizAnswer" components
- "components": flat array, never nest one object inside another, closed with ] before the final }
- No comma after the last element of an array or object
- Ids are fixed: the cards are "q1", "q2", "q3" and the answers of card "q1" are "q1a1", "q1a2", "q1a3"
- "answers" inside a QuizCard lists ID STRINGS, never the answer texts
    WRONG: "answers": ["Paris", "Rome", "Madrid"]
    RIGHT: "answers": ["q1a1", "q1a2", "q1a3"]
- "answer" inside a QuizAnswer is the human readable answer text, NEVER an id
    WRONG: {"id": "q1a1", "component": "QuizAnswer", "answer": "q1a1", "index": 0, "isCorrect": true}
    RIGHT: {"id": "q1a1", "component": "QuizAnswer", "answer": "Paris", "index": 0, "isCorrect": true}
- Exactly one "QuizTitle" with id "title" comes first after root and holds a short title for the whole 
quiz
- Each question adds EXACTLY 4 objects: 1 QuizCard followed by its 3 QuizAnswer
- Root "children": ONLY "title" and the QuizCard ids. NEVER list QuizAnswer ids there
- "questionIndex" is zero-based, "totalQuestions" is the same in every card
- Each QuizAnswer: "index" is zero-based inside its card, and EXACTLY one answer per card has 
"isCorrect": true
- QuizAnswer has no other fields - never add "action" or "text"
- Plain text only inside strings: no backslashes, no LaTeX - spell symbols out in words

The example below is a quiz about world capitals. Copy its STRUCTURE exactly, but write your own title, 
questions and answers from the provided material:
```json
{"version": "v0.9", "createSurface": {"surfaceId": "quiz", "catalogId": 
"https://a2ui.org/specification/v0_9/basic_catalog.json", "sendDataModel": true}}
```
```json
{
  "version": "v0.9",
  "updateComponents": {
    "surfaceId": "quiz",
    "components": [
      {"id": "root", "component": "Column", "children": ["title", "q1", "q2", "q3"]},
      {"id": "title", "component": "QuizTitle", "title": "World Capitals"},
      {"id": "q1", "component": "QuizCard", "question": "Which city is the capital of France?", 
      "questionIndex": 0, "totalQuestions": 3, "answers": ["q1a1", "q1a2", "q1a3"]},
      {"id": "q1a1", "component": "QuizAnswer", "answer": "Paris", "index": 0, "isCorrect": true},
      {"id": "q1a2", "component": "QuizAnswer", "answer": "Marseille", "index": 1, "isCorrect": false},
      {"id": "q1a3", "component": "QuizAnswer", "answer": "Lyon", "index": 2, "isCorrect": false},
      {"id": "q2", "component": "QuizCard", "question": "Which city is the capital of Japan?", 
      "questionIndex": 1, "totalQuestions": 3, "answers": ["q2a1", "q2a2", "q2a3"]},
      {"id": "q2a1", "component": "QuizAnswer", "answer": "Osaka", "index": 0, "isCorrect": false},
      {"id": "q2a2", "component": "QuizAnswer", "answer": "Tokyo", "index": 1, "isCorrect": true},
      {"id": "q2a3", "component": "QuizAnswer", "answer": "Kyoto", "index": 2, "isCorrect": false},
      {"id": "q3", "component": "QuizCard", "question": "Which city is the capital of Canada?", 
      "questionIndex": 2, "totalQuestions": 3, "answers": ["q3a1", "q3a2", "q3a3"]},
      {"id": "q3a1", "component": "QuizAnswer", "answer": "Toronto", "index": 0, "isCorrect": false},
      {"id": "q3a2", "component": "QuizAnswer", "answer": "Montreal", "index": 1, "isCorrect": false},
      {"id": "q3a3", "component": "QuizAnswer", "answer": "Ottawa", "index": 2, "isCorrect": true}
    ]
  }
}
```
FINAL RULE: two ```json blocks in total, createSurface first. Ids like "q1a1" appear only in 
"id" and in "answers" lists - every "answer" field holds real text a student could pick.
''';

final quizGenerationPrompt =
    '''
$quizContentPrompt
OUTPUT FORMAT - STRICT JSON RULES:
- Return ONLY raw JSON. Start with { and end with }
- NEVER put a comma after the last element of an array or object
- every "answers" value is an array enclosed in square brackets
- "questions": array of exactly 3 question objects, closed with ] before the final }
- Each question object: "question" (string), "answers" (EXACTLY 3 strings, first is correct), 
"correctAnswerIndex" (always exactly 0)
- Use only plain text inside strings: no backslashes, no LaTeX - spell symbols out in words

Follow this skeleton exactly (structure only):
{
  "title": "...",
  "questions": [
    {
      "question": "...",
      "answers": ["correct answer", "wrong answer", "wrong answer"],
      "correctAnswerIndex": 0
    }
  ]
}
FINAL RULE: the very FIRST character of your reply is { and the very LAST character is }.
Markdown is forbidden: never output the characters ``` anywhere.
''';
