def split_and_print(input_string, output_file):
    with open(output_file, 'w') as f:
        for i in range(0, len(input_string), 4):
            chunk1 = input_string[i+2:i+4]
            chunk2 = input_string[i:i+2]
            f.write(chunk1 + '\n' + chunk2 + '\n' if i + 4 < len(input_string) else chunk1 + '\n' + chunk2)

input_string = "d005d008d005d00ec015320a1200e00071203122325faa01c008e000552017583122325faa01c00ee0007300"
split_and_print(input_string, 'output.txt')
