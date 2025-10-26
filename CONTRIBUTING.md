# Contributing Guide

We welcome your interest in developing this project! We appreciate any contribution, whether it's fixing bugs, adding 
new features, or improving documentation. To make the process as smooth as possible, please review this guide.

## How to Contribute

The basic process for making changes is as follows:

1.  **Fork the repository:** Create your own copy of the repository on GitHub.
2.  **Clone the fork:** `git clone https://github.com/YOUR_USERNAME/DenisLopatin-server.git`
3.  **Create a branch:** Create a new branch for your changes (`git checkout -b feature/my-new-feature` or `git checkout -b fix/bug-fix`).
4.  **Make changes:** Write code, fix a bug, update configuration.
5.  **Test:** Ensure your changes haven't broken existing functionality. Run the Playwright tests (see the "Testing" section).
6.  **Commit changes:** `git commit -m "feat: Add support for a new service"` (try to follow [Conventional Commits](https://www.conventionalcommits.org/) if possible).
7.  **Push changes to your fork:** `git push origin feature/my-new-feature`
8.  **Create a Pull Request (PR):** Open a PR from your branch to the `main` branch of the main repository.

## Reporting Bugs (Issues)

If you find a bug:

1.  **Check existing Issues:** Perhaps this bug has already been reported.
2.  **Create a new Issue:** If the bug hasn't been reported, create a new Issue with a clear and descriptive title.
3.  **Describe the problem:**
    * Specify your Docker version, Docker Compose version, and your OS.
    * Describe the steps to reproduce the error.
    * Describe the expected and actual behavior.
    * Attach error logs (`docker logs <container_name>`) or screenshots if necessary.

## Suggesting Enhancements (Feature Requests)

If you have an idea to improve the project:

1.  **Check existing Issues:** Perhaps a similar idea is already being discussed.
2.  **Create a new Issue:** Describe your idea, explain the problem it solves, and why it would be beneficial for the project.

## Setting Up the Development Environment

Before making changes, you need to set up the project locally. Detailed instructions are in the [README.md](README.md) file.

## Code Style and Configuration

* **Docker Configurations:** Try to follow the existing style in `docker-compose.yml` and `Dockerfile`s. Use comments for non-trivial solutions.
* **Bash Scripts:** Use `set -euo pipefail`. Break down complex logic into functions. Add comments.
* **Playwright Tests:** Follow the structure and style of existing tests. Use reliable selectors and explicit assertions (`expect`).

## Testing

The project uses Playwright for E2E testing.

* **Running tests:** Use the command `npm test`.
* **Adding/Updating tests:** If your changes affect functionality covered by tests, update them. If you add new functionality, please add tests for it as well.

Ensure all tests pass successfully before creating a Pull Request.

To run the full project test cycle, execute the command `./tests/tests.sh`. Enter the system's `root` user password when 
prompted; this is necessary to create entries in `/etc/hosts` on WSL/Linux or `/private/etc/hosts` on macOS.

## Pull Requests (PR)

* **Description:** Provide a clear description of what your PR does and what problem it solves. Reference the related Issue (e.g., `Fixes #123`).
* **Small PRs:** Try to make small, focused PRs. They are easier to review and merge.
* **Passing Tests:** Ensure all automated checks (GitHub Actions, if configured) and local tests pass.
* **Review:** Be prepared for discussion and making changes based on the review feedback.

## License

By contributing to this project, you agree that your changes will be licensed under the [MIT License](LICENSE) used by
this project.

Thank you for your contribution!
