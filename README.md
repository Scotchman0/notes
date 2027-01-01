# notes
simple CLI notes-app, for quick-reference on the fly, like TLDR but with your own entries for faster lookup

Feel free to use/modify/share/contribute. NO AI was used for this project, and I will reject PRs submitted by AI tools, or appear to be heavily influenced by AI systems. The challenge is the point. The project is written in bash, and is designed to have as few dependencies as possible, using only what ships with a lightweight linux install.

~WR/Scotchman0

# notes - your local library of quick notes

Based on the [Zettelkastan method of notetaking](https://zettelkasten.de/overview/) this tool is designed to help facilitate fluid notetaking and recall on-demand without leaving your command line/shell. This tool is written entirely in **bash** and requires no dependencies and is expected to work on basically anything you boot it up on, but was largely written for linux and raspberry pis and the like. 

The tool is customizable and allows for interfacing with different readers and writing programs as an organizing layer. By default, the application will create a folder called `~/my-notes/` and all notes you create will land in this directory. Starting in version `6.0` and later, sub-directories called `projects` can now be leveraged to create categories for your notes and organize them without sacrificing search-ability. 
 

# Customizable by default:
Notes is effectively a glorified wrapper and organizing system for text files. It can be used to call your preferred writing software and viewer to review your files, and can be used to organize your thoughts, document findings, or even write a book! The notes command acts as a shortcut to call your preferred editing software and create a file or modify a file without having to think about it. Think of it like a digital filing cabinet where you can fire off a quick idea or note to yourself for the future and find it again easily without leaving the command line.

After installation and setup, run `notes -v` once to kickstart the config if you haven't done so, then run `notes --settings` to open the settings panel and review the following:
- Reader selection **myreader**: uses `cat` by default to print to cli when getting started, but you can (and should) update to any other binary/executable or option set like `bat` (my preference), `glow` `less` `xdg_open` or `firefox` for example. If passing an argument like a pager command to your reader, wrap the command in quotes:
`myreader='bat --wrap=word'` or `myreader='glow -p'`, otherwise accepts commands available in your path: `myreader=less`

- editor selection **myeditor**: defaults to `vi` for universal access at installation + immediate access to the settings, but can be updated to anything that can write to text to suit your needs: `vim, nano, subl, libreoffice` etc. If you aren't familiar with `vi`, open the file `~/.notes.conf` with your preferred editor after running `notes -h` once to create the config file during startup, and then change `myeditor=vi` to something else: `myeditor=nano` or other writing tool you are more comfortable with that is installed on your machine.

- The notes tool does not automatically append a filetype by default, and this configuration is determined by the variable **notes_extension** (default `null`). Setting this option to something like `.md,.txt,.log` (requires dot prefix) will auto-append the extension when you name a new note for you. If you set the extension to **.txt** for example, leaving the note name blank: `mycoolnote` will auto-update to: `mycoolnote.txt`, and `mycoolnote.md` will be respected/saved as a markdown because it was specified. 

You can always name the file type yourself if preferred, but file extensions are NOT REQUIRED for this tool to function - ease of access is purpose of the tool, and file-extensions, while helpful for export and visibility in other systems, are not a requirement if you're opening files in the shell, though a .md file will display differently than a .txt in an editor or reader like `vim`, it may not matter if your note is a reminder about a process you used to fix the internet that one time on your home router for example.

# Organization and handling update in version 6.0 and later!
- Notes automatically defaults to `~/my-notes/` (auto-created) but you can redirect this anywhere more convenient like a common directory or secure log location. Sub-projects are nested under the **default** project (~/my-notes). Projects can be created under that default folder: `~/my-notes/poetry` or `~/my-notes/code-review` or `~/my-notes/tips-and-tools`

- List your projects with: `notes --projects` and select (or create) your project with `notes --project <project-name>`

- Move a file from one project to another with the `--mv` function: `notes --mv <note-name> <target-project>` # does not support file rename at this time.

- Rename notes with the `--rename` function: `notes --rename <note-name-old> <note-name-new>` #does not support file moves at this time.

- Use the `-s|--stats` function to report on word count and line count (v.6.0.1) and list notes by creation date with `notes -lt|--latest`


# User modifiable Settings: (run `notes --settings` to modify or edit the file: `~/.notes.conf` directly:)
~~~
# Default Directory for Notes storage (leave out trailing slash on target dir):
mypath=~/my-notes

# Current Working directory (set null by default) will be dynamically updated by notes during use for context mapping
workdir=

# Default editor for creating new notes with -n option (initially set to vi for most common compatability but accepts any file editor in your path)
# examples: vi, vim, nano, subl, libreoffice
myeditor=vi

# Default Display handler (How do you want your notes to be presented to you for viewing?)
# examples: cat, less, more, glow, firefox
myreader=cat

# Default Filetype extension: (accepts .md|.log|.txt etc) Set to null by default so you can name files explicitly during creation or skip entirely
# when unset - notes are named as filename with no extension, but are just text files and can be renamed or opened with any reader
# be aware that when set the system will auto-append if left blank, and will no longer accept a no-extension filename.
notes_extension=''
~~~

# getting started with notes: 

1. clone this repository: `git clone https://github.com/scotchman0/notes`

2. ensure `notes` is executable - cd into the notes folder and run the following: `$ chmod +x notes`

2. make a softlink in your ~/bin directory (or another folder in your $PATH:)
`$ ln -s ~/path/to/github/notes/notes ~/bin/notes`

3. Set up autocompletion tabbing in your `~/.bashrc` by appending the following lines to that file:
~~~
alias notes='. ~/.notes.conf && notes'
~~~

4. Run `notes` once with no arguments from your terminal to execute the auto setup or `notes -h` for help or 'notes example' for a welcome file example that provides options on getting started + basic usage.

# updating notes if you have an older version:

Notes will automatically update itself if you pull the new binary from github and will make the required changes to the config file while preserving your previous setings for the user-variables. It is recommended to ensure that your `~/.bashrc` has the following lines added to ensure that project auto-completion works after updating. Using an alias as exampled below ensures we always source the config file before executing the command string so that note indexes are populated in the shell.

~~~
alias notes='. ~/.notes.conf && notes'
~~~

# USAGE: (also visible with: $ notes --help)

`notes {options} {arguments}`


~~~
OPTIONS AND FLAGS:

    COMMAND                   DESCRIPTION                      
    (ALTERNATIVE COMMAND)

    -h                       show brief help
    (--help)


    //PROJECT NAVIGATION COMMANDS:
    ------------------------------
    --project <name>          change to a target project or create a new project. Name the new folder or specify 'default' or '..' to return to top
    (--new-project|--new-folder)   

    --del-proj <name>         delete project (cannot delete project default, cannot delete project with notes remaining)
    (--delete-project|--rmdir)


    //FILE SEARCH COMMANDS:
    ------------------------------
    -l                        list note titles for current project target project
    (--list|-ls|--list-notes)

    -lt                       list notes - sort by last modified (time - similar to 'ls -lrt' - latest at bottom)
    (--latest)

    -la                       list note titles in all projects (may be noisy depending on note density)
    (--list-all)

    --projects                list all available projects
    (-lp|--lp|--list-folders|--folders)

    -g <string>               greps quoted string (use quotes for multi-word) match + 2 lines appended output (uses '-i' option by default)
    (--grep)

    -f <string>               find file - uses string match (accepts quotes) and displays note titles with positive hit in local project
    (-k|--find|--search)      or all projects when called from default project: $ notes -k "string"


    //FILE EDITING COMMANDS:
    ------------------------------
    -n <note-name>            opens <editor> in ${mypath}/<note_name> (sets a filetype if set in settings)
    (--new)                   name the file explicitly with filetype if desired (notes -n myfile.md)

    -e <note-name>            opens $myeditor in ${mypath}/<note_name> when named - currently works the same as (-n)
    (--edit)

    --rename <note-name>      rename a note, to update with a file extension or change the title directly in same project

    --mv <note-name> <proj>   move a note from current dir to target project (does not support rename on move currently)
    (--move|-mv)

    -d <note-name>            deletes note: notes -d <note_name> --> (ask to confirm=true)
    (--delete)

    -p <note-name>            prints content of note directly to stdout via 'cat' for copy/paste from the shell
    (--print)


    //MANAGEMENT COMMANDS:
    ------------------------------
    -v                        prints the current version of the software
    (--version)

    -s                        prints stats for the target note (line, count, word count, date/time last modified)
    (--stats)

    --settings                opens the settings panel and allows modification of the default configuration/experience


    //USAGE EXAMPLES:
    ------------------------------
    # open a file with your default reader: currently set to $myreader
    $ notes example #open the note named 'example' for viewing.

    # grep for a string in existing notes:
    $ notes -g 'welcome' #greps for existing notes with the word 'welcome' + two subsequent lines for context and the note name

    # search for a string in current project (or sub-project if in default and includes path):
    $ notes -k 'welcome' #searches for string match within target notes in available project and returns note name hits.

    # create a new note or edit an existing note
    $ notes -n new_note # runs $myeditor at ${mypath}/new_note

    # change target directories for work contexts:
    $ notes --project my_book #changes to existing directory $mypath/my_book or prompts to create it

    # list available projects available to work in:
    $ notes --projects #prints list of available projects including default which is top-level

    # delete a project:
    $ notes --del-proj drafting #checks to determine if project drafting is empty, if it is, prompts for deletion of folder

    # move a note from project A to project B:
    (while in project "drafts")
    $ notes -mv first_draft.md editing_project #moves file first_draft.md to project "editing_project"
    (while in project default, moving a file from folder "drafts")
    $ notes -mv drafts/first_draft.md editing_project #moves target file from subdirectory drafts/ to target subdirectory editing_project

    # print a file to stdout (cat the contents of the file for piping elsewhere)
    $ notes -p <note-name> #overrides reader settings and sends content to STDOUT

    # print version settings:
    $ notes -v

    to learn more, try the command: 'notes example'
~~~
 
 ![Screenshot_20210824_122451](https://user-images.githubusercontent.com/35974491/130654524-59f26288-1fba-44a8-b461-162695795020.png)
 

try the command: **notes example** for getting started


# tab auto-completion in version 6.0 and later requires the following in your ~/.bashrc config:

~~~
alias notes='. ~/.notes.conf && notes'
~~~
 
 
 # EXAMPLE of quick recall/match/grep features:
 
![Screenshot_20210824_122737](https://user-images.githubusercontent.com/35974491/130654683-d4eb0a44-6300-4509-9d38-e08c88211d09.png)


# PATCH NOTES
//Release 6.0.0
#Major revision updates:
~~~
# - Added note folder handling and subdirectory navigation
# - File renaming and movement
# - File search and grep to be work directory dependent
# - Added multiple new navigational flows and sub-flags
# - versioning reporting
# - Modification of auto-append filetype feature to ignore existing filetypes
# - Modification of auto-complete feature to stop trimming filename extensions if present
# - Preserved legacy file handling behavior to prevent user impacts
# - removed -d! option due to increased risk to data loss and visibility impacts across folders
~~~
