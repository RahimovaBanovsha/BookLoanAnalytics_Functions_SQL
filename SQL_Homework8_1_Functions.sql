--- Functions ---

--- function 1 ---
Create Function fn_BooksWithMinPagesByPublisher(@PublisherId int)
returns table 
as 
return (
	Select b.Id, b.Name, b.Pages from Books b
	Where b.Id_Press=@PublisherId
	and b.Pages=(
		Select Min(Pages) from Books where Id_Press=@PublisherId	
	)
)

Select * from fn_BooksWithMinPagesByPublisher(3)

--- function 2 ---
Create function fn_PublishersWithAvgPagesAbove(@N int)
returns table
as 
return(
	Select p.Id, p.Name from Press p
	Join Books b on b.Id_Press=p.Id
	Group by p.Id,p.Name
	Having avg(b.Pages)>@N
)

Select * from fn_PublishersWithAvgPagesAbove(400)

--- function 3 ---
Create function fn_TotalPagesByPublisher(@PublisherId int)
returns int
as 
Begin
	Declare @TotalPages int
	Select @TotalPages=sum(Pages) from Books
	Where Id_Press=@PublisherId
	Return isnull(@TotalPages,0);
End

Select dbo.fn_TotalPagesByPublisher(2) as TotalPages

--- function 4 ---
Create function fn_StudentsByDateRange(@StartDate Date, @Enddate Date)
returns table 
as
return (
	Select distinct s.FirstName,s.LastName from Students s
	Join S_Cards sc on s.Id=sc.Id_Student
	Where sc.DateOut between @StartDate and @EndDate 
)

Select * from fn_StudentsByDateRange('2000-01-01', '2001-12-31')

--- function 5 ---
Create function fn_CurrentStudentByBookAndAuthor(
@BookName nvarchar(100), @AuthorFirstName nvarchar(100),@AuthorLastName nvarchar(100))
returns table 
as
return (
	Select s.Firstname,s.LastName from Students s
	Join S_cards sc on s.Id=sc.Id_Student
	Join Books b on sc.Id_Book=b.Id
	Join Authors a on b.Id_Author=a.Id
	Where a.FirstName=@AuthorFirstName and
	a.LastName=@AuthorLastName and
	b.Name=@BookName and sc.DateIn is null
)

Select* from fn_CurrentStudentByBookAndAuthor('Visual Basic 6', 'Boris', 'Carpov')

--- function 6 ---
Create function fn_PublishersWithTotalPagesAbove(@MinPages int)
returns table 
as return(
	Select p.Id, p.Name, TotalPages=Sum(Isnull(b.Pages,0)) from Press p
	Join Books b on p.Id=b.Id_Press
	Group by p.Id,p.Name
	Having Sum(Isnull(b.Pages,0))>@MinPages
)

Select * from fn_PublishersWithTotalPagesAbove(1000)

--- function 7 ---
Create function fn_MostPopularAuthorAmongStudents()
returns table
as 
return(
	Select Top 1 a.FirstName, a.LastName, BooksTakenCount=Count(*) from Authors a
	Join Books b on a.Id=b.Id_Author
	Join S_Cards sc on sc.Id_Book=b.Id
	Join Students s on s.Id=sc.Id_Student
	Group by a.FirstName,a.LastName
	Order by Count(*) desc
)

Select * from fn_MostPopularAuthorAmongStudents()

--- function 8 ---
Create function fn_CommonBooksTakenByStudentsAndTeachers()
returns table
as 
return(
	Select b.Name from Books b
	Join S_Cards sc on sc.Id_Book=b.Id

	Intersect

	Select b.Name from Books b
	Join T_Cards tc on tc.Id_Book=b.Id
)

Select * from fn_CommonBooksTakenByStudentsAndTeachers()

--- function 9 ---
Create function fn_StudentsNotTakenBooksCount()
returns int
as 
Begin
	Declare @NotTakenCount int
	Select @NotTakenCount=Count(*) from Students s
	Where not exists(
		Select 1 from S_Cards sc 
		Where sc.Id_Student=s.Id)

	return @NotTakenCount 
End

Select dbo.fn_StudentsNotTakenBooksCount() as NotTakenBooksStudentCount

--- function 10 ---
Create function fn_LibrariansAndIssuedBooksCount()
returns table
as
return(
	Select l.Id, l.FirstName, l.LastName, IssuedBooksCount=
			(
				Select Count(*) from S_Cards sc where sc.Id_Lib=l.Id
			)+(
				Select Count(*) from T_Cards tc where tc.Id_Lib=l.Id
			)
	from Libs l
)

Select * from fn_LibrariansAndIssuedBooksCount()
