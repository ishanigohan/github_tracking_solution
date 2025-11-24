# GitHub Activity Analyzer

This project is a small Rails API application built for a take-home exercise. It retrieves a GitHub user’s recent public activity and summarizes how active they are across the repositories they’ve interacted with. The API returns the user’s top event types per repository and also identifies which repositories are owned by that user.

The implementation focuses on clean architecture, error handling, test coverage, and maintainable code structure.

# Requirements & Features

The application works with GitHub’s public API. As specified in the assignment, no API key or authentication token is used. Public events can be fetched anonymously, although GitHub applies a rate limit for unauthenticated requests.

The application provides:

An endpoint to fetch recent public GitHub activity for a user

Grouping of events by repository

The three most frequent event types per repository

Indication of whether the user owns each repository

Proper separation of responsibilities (controller → service → API client)

Rubocop formatting (Rails Omakase)

RSpec test coverage

Error handling and Rails-style logging

No persistence layer required

# Project Setup

1. Ruby Version

The project uses Ruby 3.3.x.
If you're using rbenv, you can set it up as follows:

rbenv install 3.3.5
rbenv global 3.3.5

Confirm with:

ruby -v

2. Install Gems

Install the required gems:

bundle install

3. Starting the Server
rails s


The API will be available at:

http://localhost:3000

API Usage
Endpoint
GET /api/v1/github/:username/activity

Example
GET http://localhost:3000/api/v1/github/ge0ffrey/activity

Example Response
{
  "user": "ge0ffrey",
  "repositories": [
    {
      "name": "some-repo",
      "owned": false,
      "top_events": ["PushEvent", "PullRequestEvent", "IssueCommentEvent"]
    }
  ]
}

# Architecture

The project follows a straightforward separation of concerns:

1. Controller

Handles incoming requests, validates parameters, and responds with JSON.

2. Service Layer

Processes raw GitHub event data:

Organizes events by repository

Counts frequencies

Determines the top three types

Checks repo ownership

3. API Client

Uses Faraday to communicate with GitHub.
This keeps HTTP concerns isolated and easy to test/mock.

4. Logging

GitHub API requests and errors are logged using standard Rails logging.
Errors include HTTP status and message to make debugging straightforward.

5. No Database

The assignment did not require persistence.
All processing happens in-memory.

6. Error Handling

The application includes guards for:

Invalid GitHub usernames

GitHub rate limits

Network failures

Unexpected response formats

Each error returns a clean JSON structure with an informative message.
Errors also appear in log/development.log.

7. Running Tests

RSpec is used for unit and request tests.

To run the suite:

bundle exec rspec


Test coverage includes:

API client behavior

Event processing service

API endpoint request specs

Mocked Faraday calls (no real network requests in tests)

8. Code Style

Rubocop with Rails Omakase rules is included:

bundle exec rubocop


To automatically correct safe style issues:

bundle exec rubocop -A

# Supporting Documentation
questions.txt

Lists assumptions and questions that would typically be asked during a real assignment

choices.txt

Explains reasoning behind technical decisions

These documents help reviewers understand the thought process behind the implementation.

# Future Enhancements (Optional)

Although the assignment is backend-only, the API could easily support a small UI. Possible additions include:

A simple HTML dashboard

A React frontend consuming the API

Visual charts summarizing activity trends

These are intentionally out of scope but straightforward to add later.

# Final Notes

The project is intentionally kept small and focused to match the expectations of a take-home exercise. It demonstrates:

Understanding of Rails API mode

Clean code structure

Thoughtful handling of an external API

Practical test coverage

Awareness of maintainability, style, and architecture

GitHub's public events endpoints work without authentication

Authetication required only if 
exceed rate limits:
a.) Unauthenticated requests = 60 requests per hour
b.) Authenticated requests = 5,000 per hour


# Test Coverage
SimpleCov starts automatically whenever RSpec is executed. After the suite finishes, a coverage report is generated inside:

coverage/index.html


Open this file in your browser to view a breakdown of which files and lines are covered by tests.

Running Tests With Coverage

Execute the full RSpec suite:

rspec