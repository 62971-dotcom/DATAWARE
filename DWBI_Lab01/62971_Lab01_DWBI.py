# Lab 01: Introduction to Python & GPA Calculator
# Name: Zain Mazhar
# SAP ID: 62971
# Course: Data Warehousing & Business Intelligence (DWBI)

import tkinter as tk
from tkinter import ttk, messagebox

# Standard 4.0 letter grade mapping
GRADE_POINTS = {
    "A+": 4.0,
    "A": 4.0,
    "A-": 3.7,
    "B+": 3.3,
    "B": 3.0,
    "B-": 2.7,
    "C+": 2.3,
    "C": 2.0,
    "C-": 1.7,
    "D+": 1.3,
    "D": 1.0,
    "F": 0.0
}


def get_grade_point(letter_grade):
    # Clean spaces/case and return grade point, or None if invalid
    cleaned = letter_grade.strip().upper()
    return GRADE_POINTS.get(cleaned, None)


def calculate_gpa(courses):
    # courses is a list of tuples: (course_name, credit_hours, grade, grade_point)
    total_credits = 0.0
    total_quality_points = 0.0

    for name, credits, grade, gp in courses:
        total_credits += credits
        total_quality_points += credits * gp

    if total_credits == 0:
        return 0.0, 0.0

    gpa = total_quality_points / total_credits
    return total_credits, gpa


def print_gpa_report(courses, total_credits, gpa):
    print("\n" + "=" * 62)
    print(f"{'Course Name':<28} {'Credits':>8} {'Grade':>8} {'Points':>8}")
    print("-" * 62)
    for name, credits, grade, gp in courses:
        print(f"{name:<28} {credits:>8.1f} {grade:>8} {gp:>8.2f}")
    print("-" * 62)
    print(f"{'Total Credit Hours:':<28} {total_credits:>8.1f}")
    print(f"{'Semester GPA:':<28} {gpa:>8.2f}")
    print("=" * 62)


# --- CLI Version ---

def get_valid_course_count():
    while True:
        try:
            count = int(input("Enter number of courses in this semester: "))
            if count <= 0:
                print("Number of courses must be at least 1. Try again.")
                continue
            return count
        except ValueError:
            print("Invalid input! Please enter a whole number (e.g. 5).")


def get_valid_credits():
    while True:
        try:
            credits = float(input("  Credit hours (e.g. 3 or 4): "))
            if credits <= 0 or credits > 6:
                print("  Credit hours must be between 0.5 and 6. Try again.")
                continue
            return credits
        except ValueError:
            print("  Invalid number! Please enter numeric credit hours.")


def get_valid_grade():
    valid_list = ", ".join(GRADE_POINTS.keys())
    while True:
        grade = input("  Letter grade (e.g. A, B+, C-): ").strip().upper()
        gp = get_grade_point(grade)
        if gp is None:
            print(f"  Invalid grade! Allowed grades: {valid_list}")
            continue
        return grade, gp


def run_cli_gpa_calculator():
    print("\n--- Semester GPA Calculator (CLI) ---")
    num_courses = get_valid_course_count()
    courses = []

    for i in range(1, num_courses + 1):
        print(f"\nCourse {i} of {num_courses}:")
        while True:
            name = input("  Course name: ").strip()
            if name:
                break
            print("  Course name cannot be empty.")

        credits = get_valid_credits()
        grade, gp = get_valid_grade()
        courses.append((name, credits, grade, gp))

    total_credits, gpa = calculate_gpa(courses)
    print_gpa_report(courses, total_credits, gpa)


# --- GUI Version (Tkinter) ---

def launch_gpa_gui():
    root = tk.Tk()
    root.title("Semester GPA Calculator - Lab 01")
    root.geometry("540x440")
    root.resizable(False, False)

    courses = []

    input_frame = tk.Frame(root, padx=15, pady=10)
    input_frame.pack(fill="x")

    tk.Label(
        input_frame,
        text="Semester GPA Calculator",
        font=("Segoe UI", 14, "bold")
    ).grid(row=0, column=0, columnspan=2, pady=(0, 10))

    tk.Label(input_frame, text="Course Name:").grid(row=1, column=0, sticky="w", pady=4)
    entry_course = tk.Entry(input_frame, width=32)
    entry_course.grid(row=1, column=1, sticky="w", pady=4)

    tk.Label(input_frame, text="Credit Hours:").grid(row=2, column=0, sticky="w", pady=4)
    entry_credits = tk.Entry(input_frame, width=14)
    entry_credits.grid(row=2, column=1, sticky="w", pady=4)

    tk.Label(input_frame, text="Letter Grade:").grid(row=3, column=0, sticky="w", pady=4)
    grade_var = tk.StringVar(value="A")
    grade_box = ttk.Combobox(
        input_frame,
        textvariable=grade_var,
        values=list(GRADE_POINTS.keys()),
        state="readonly",
        width=11
    )
    grade_box.grid(row=3, column=1, sticky="w", pady=4)

    btn_frame = tk.Frame(root, padx=15, pady=5)
    btn_frame.pack(fill="x")

    listbox = tk.Listbox(root, width=68, height=9, font=("Consolas", 9))
    listbox.pack(padx=15, pady=6)

    result_var = tk.StringVar(value="Total Credits: 0.0   |   Semester GPA: 0.00")
    tk.Label(
        root,
        textvariable=result_var,
        font=("Segoe UI", 11, "bold"),
        fg="#1a5276"
    ).pack(pady=8)

    def add_course():
        name = entry_course.get().strip()
        credits_text = entry_credits.get().strip()
        grade = grade_var.get()

        if not name:
            messagebox.showerror("Input Error", "Please enter a course name.")
            return

        try:
            credits = float(credits_text)
            if credits <= 0 or credits > 6:
                raise ValueError
        except ValueError:
            messagebox.showerror("Input Error", "Credit hours must be a number between 0.5 and 6.")
            return

        gp = get_grade_point(grade)
        courses.append((name, credits, grade, gp))
        listbox.insert(tk.END, f"{name:<28} | Cr: {credits:<4.1f} | Grade: {grade:<2} | GP: {gp:.1f}")

        entry_course.delete(0, tk.END)
        entry_credits.delete(0, tk.END)
        entry_course.focus()

    def remove_selected():
        sel = listbox.curselection()
        if not sel:
            messagebox.showinfo("Select Course", "Please select a course from the list to remove.")
            return
        idx = sel[0]
        listbox.delete(idx)
        courses.pop(idx)

    def show_gpa():
        if not courses:
            messagebox.showwarning("No Courses", "Please add at least one course first.")
            return
        tot_cr, gpa = calculate_gpa(courses)
        result_var.set(f"Total Credits: {tot_cr:.1f}   |   Semester GPA: {gpa:.2f}")

    def clear_all():
        courses.clear()
        listbox.delete(0, tk.END)
        result_var.set("Total Credits: 0.0   |   Semester GPA: 0.00")

    tk.Button(btn_frame, text="Add Course", command=add_course, width=12).pack(side="left", padx=(0, 6))
    tk.Button(btn_frame, text="Remove", command=remove_selected, width=10).pack(side="left", padx=6)
    tk.Button(btn_frame, text="Calculate GPA", command=show_gpa, width=13).pack(side="left", padx=6)
    tk.Button(btn_frame, text="Clear", command=clear_all, width=8).pack(side="left", padx=6)

    root.mainloop()


if __name__ == "__main__":
    print("GPA Calculator - Zain Mazhar (SAP: 62971)")
    print("1. Run CLI GPA Calculator")
    print("2. Launch GUI GPA Calculator")

    while True:
        choice = input("Choose an option (1 or 2): ").strip()
        if choice == "1":
            run_cli_gpa_calculator()
            break
        elif choice == "2":
            launch_gpa_gui()
            break
        else:
            print("Invalid choice. Please enter 1 or 2.")
