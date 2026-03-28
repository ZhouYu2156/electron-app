
echo "$1"

if [ -z "$1" ]
  then
    echo "Please enter a commit message"
    exit 1
fi

if [ -z "$2" ]
  then
    echo "Please enter a branch name"
    exit 1
fi

git add .

git commit -m "$1"

git push githubware $2
