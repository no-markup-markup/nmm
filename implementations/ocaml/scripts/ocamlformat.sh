for file in $(ls src/*.ml)
do
  ocamlformat -i $file
done
