FROM ubuntu:24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash-completion ca-certificates curl gh git gnupg jq less make nano openssh-client python3 sudo \
 && rm -rf /var/lib/apt/lists/*

# Ubuntu's image already has a user with ID 1000. Replace it with "student".
# The two folders are created here so that the volumes mounted on them belong to student.
# With an empty .config/git/config in place, `git config --global` writes there, so it survives a rebuild too.
RUN userdel --remove ubuntu \
 && useradd --create-home --uid 1000 --shell /bin/bash student \
 && echo 'student ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/student \
 && install -d -o student -g student \
      /home/student/git-together-work /home/student/.config /home/student/.config/git \
 && install -o student -g student -m 644 /dev/null /home/student/.config/git/config

# The lab folder comes from your computer, so git may see a different owner. Trust it.
RUN git config --system --add safe.directory /workspace

# When git needs an editor, open a friendly one
ENV EDITOR=nano LANG=C.UTF-8

USER student
WORKDIR /workspace
