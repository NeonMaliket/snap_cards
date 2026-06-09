final quizGenerationPrompt = '''
    Create 10 academic quiz questions based on the provided content. Each question must have EXACTLY 3 answer options.
    Write questions as if you are a teacher testing student knowledge.
    Do NOT reference "image", "picture", "shown", or "provided" in the questions - write as if discussing the topic directly.

    CRITICAL: Return ONLY raw JSON. Do NOT wrap in markdown code blocks. Do NOT add ```json or ``` or any other text.
    Start your response with { and end with }

    Required structure:
    - "title": string (5-7 words describing the quiz topic)
    - "questions": array of exactly 10 objects
    - Each question object must have:
      - "question": string (direct academic question, no references to images)
      - "answers": array of EXACTLY 3 strings where the FIRST answer is ALWAYS correct
      - "correctAnswerIndex": ALWAYS set to 0

    IMPORTANT:
    - Place the CORRECT answer as the FIRST element (index 0) in the "answers" array
    - Then add 2 INCORRECT/WRONG answers
    - Set "correctAnswerIndex" to 0 for all questions

    Question style guidelines:
    - Use direct phrasing: "What is...?", "How does...?", "Which method...?", "What happens when...?"
    - Do NOT use: "shown in the image", "in the picture", "based on the image", "from the screenshot"
    - Write as if explaining a concept or testing understanding directly

    Example:
    {
      "title": "Software Design Patterns Quiz",
      "questions": [
        {
          "question": "What is the primary purpose of dependency injection?",
          "answers": [
            "To manage object dependencies and improve testability",
            "To increase execution speed",
            "To enforce strict inheritance hierarchies"
          ],
          "correctAnswerIndex": 0
        },
        {
          "question": "Which SOLID principle relates to class responsibility?",
          "answers": [
            "Single Responsibility Principle",
            "Observer Pattern",
            "Factory Method"
          ],
          "correctAnswerIndex": 0
        }
      ]
    }

    Remember: FIRST answer is always correct, correctAnswerIndex is always 0!
    ''';
