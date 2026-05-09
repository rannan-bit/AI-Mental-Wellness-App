import smtplib
from datetime import datetime
from django.contrib import messages
from django.contrib.auth import authenticate, login, logout
from django.contrib.auth.decorators import login_required
from django.core.files.storage import FileSystemStorage
from django.http import JsonResponse
from django.shortcuts import render, redirect
from django.contrib.auth.models import User, Group

# Create your views here.
from django.views.decorators.csrf import csrf_exempt

from myapp.models import *


# user=User.objects.get(username='admin')
# user.set_password('12345')
# user.save()

@login_required(login_url='/myapp/login_get/')
def adminhome_get(request):
    a=Users.objects.all().count()
    b=Doctors.objects.filter(status='pending').count()
    c=Doctors.objects.filter(status='approved').count()
    return render(request,'adminhome.html',{'a':a,'b':b,'c':c})

def login_get(request):
    return render(request,'login.html')

from django.contrib.auth import authenticate, login
from django.contrib.auth.decorators import login_required
from django.contrib import messages
from django.shortcuts import redirect

# def login_post(request):
#
#     username = request.POST.get('username')
#     password = request.POST.get('password')
#
#     print(username, password)
#
#     # Check empty fields
#     if not username or not password:
#         messages.warning(request, 'Username and password are required')
#         return redirect('/myapp/login_get/')
#
#     # Authenticate user
#     check = authenticate(request, username=username, password=password)
#
#     print(check)
#
#     if check is not None:
#
#         # Login user
#         login(request, check)
#
#         print("Login Success")
#
#         # Check group
#         if check.groups.filter(name='admin').exists():
#             return redirect('/myapp/adminhome_get/')
#
#         else:
#             messages.warning(request, 'User is not admin')
#             return redirect('/myapp/login_get/')
#
#     else:
#         messages.warning(request, 'Invalid Username or Password')
#         return redirect('/myapp/login_get/')
#
#
# @login_required(login_url='/myapp/login_get/')
# def adminhome_get(request):
#     return render(request, 'adminhome.html')

def login_post(request):
    username=request.POST['username']
    password=request.POST['password']

    print(username,password,"kkkkkkkkkkkkkkkkkkkkkkkkk")
    if not username or not password:
        messages.warning(request,'username and password must be required')
        return redirect('/myapp/login_get/')
    check=authenticate(request,username=username,password=password)

    print(check,"kkkkkkkkkkkkkkkkkkk")
    if check is not None:
        login(request,check)
        print("eeeeeeeeeeeeeeeeeeeeeeeeeeeeeee")
        if check.groups.filter(name='admin').exists():
            return redirect('/myapp/adminhome_get/')
        else:
            messages.warning(request, 'Not found')
            return redirect('/myapp/login_get/')
    else:
        messages.warning(request,'Invalid User')
        return redirect('/myapp/login_get/')
@login_required(login_url='/myapp/login_get/')
def changepassword_get(request):
    return render(request,'changepassword.html')

def changepassword_post(request):
    oldpassword=request.POST['oldpassword']
    newpassword=request.POST['newpassword']
    confirmpassword=request.POST['confirmpassword']

    a=request.user
    if a.check_password(oldpassword):
        if newpassword==confirmpassword:
            a.set_password(newpassword)
            a.save()
            logout(request)
            return redirect('/myapp/login_get/')
        else:
            messages.warning(request,' Current Password and new Password does Not Match')
            return redirect('/myapp/changepassword_get/')
    else:
        messages.warning(request,'Invalid Password')
        return redirect('/myapp/changepassword_get/')

@login_required(login_url='/myapp/login_get/')
def sendreply_get(request,id):
    a=Complaint.objects.get(id=id)
    return render(request,'sendreply.html',{'data':a})


@login_required(login_url='/myapp/login_get/')
def emergencyalerts_get(request):
    a=Alert.objects.all()
    return render(request,'emergencyalerts.html',{'data':a})


@login_required(login_url='/myapp/login_get/')
def viewapproveddoctor_get(request):
    a = Doctors.objects.filter(status='approved')
    return render(request, 'viewapproveddoctor.html', {'data': a})


@login_required(login_url='/myapp/login_get/')
def viewcomplaint_get(request):
    a=Complaint.objects.all()
    return render(request,'viewcomplaint.html',{'data':a})
@login_required(login_url='/myapp/login_get/')
def viewdoctor_get(request):
    a=Doctors.objects.all()
    return render(request,'viewdoctor.html',{'data':a})


@login_required(login_url='/myapp/login_get/')
def viewuser_get(request):
    a=Users.objects.all()
    return render(request,'viewuser.html',{'data':a})
@login_required(login_url='/myapp/login_get/')
def viewfeedback_get(request):
    a=Feedback.objects.all()
    return render(request,'viewfeedback.html',{'data':a})

@login_required(login_url='/myapp/login_get/')
def viewrejecteddoctor_get(request):
    a = Doctors.objects.filter(status='rejected')
    return render(request, 'viewrejecteddoctor.html', {'data': a})

def adminapproveddoctor(request,id):
    Doctors.objects.filter(id=id).update(status='approved')
    return redirect('/myapp/viewdoctor_get/')

def adminrejecteddoctor(request,id):
    Doctors.objects.filter(id=id).update(status='rejected')
    return redirect('/myapp/viewdoctor_get/')

def sendreplypost(request):
    id=request.POST['id']
    reply=request.POST['reply']
    a=Complaint.objects.get(id=id)
    a.reply=reply
    a.status='replaid'
    a.save()
    return redirect('/myapp/viewcomplaint.html/')

def addanagram_get(request):
    return render(request,'addanagram.html')

def anagram_post(request):
    text=request.POST['text']
    shuffled=request.POST['shuffled']
    level=request.POST['level']
    obj=Anagram()
    obj.text=text
    obj.shuffled=shuffled
    obj.level=level
    obj.save()
    return redirect('/myapp/viewanagram/')



def addpuzzle_get(request):
    return render(request,'addpuzzle.html')

def addpuzzle_post(request):
    title=request.POST['title']
    file=request.FILES['file']

    fs=FileSystemStorage()
    date=datetime.now().strftime('%Y%m%d%H%M%S')+'.jpg'
    fs.save(date,file)
    path=fs.url(date)

    obj=Puzzle()
    obj.title=title
    obj.file=path
    obj.save()
    return redirect('/myapp/viewpuzzle/')

def viewanagram(request):
    a=Anagram.objects.all()
    return render(request,'viewanagram.html',{'data':a})

def viewpuzzle(request):
    a=Puzzle.objects.all()
    return render(request,'viewpuzzle.html',{'data':a})

def deleteanagram(request,id):
    Anagram.objects.get(id=id).delete()
    return redirect('/myapp/viewanagram/')

def deletepuzzle(request,id):
    Puzzle.objects.get(id=id).delete()
    return redirect('/myapp/viewpuzzle/')

def editpuzzle_get(request,id):
    a=Puzzle.objects.get(id=id)
    return render(request,'editpuzzle.html',{'data':a})


def editpuzzle_post(request):
    id=request.POST['id']
    title=request.POST['title']
    obj=Puzzle.objects.get(id=id)
    if 'file' in request.FILES:
        file = request.FILES['file']

        fs = FileSystemStorage()
        date = datetime.now().strftime('%Y%m%d%H%M%S') + '.jpg'
        fs.save(date, file)
        path = fs.url(date)
        obj.file = path
        obj.save()

    obj.title=title
    obj.save()
    return redirect('/myapp/viewpuzzle/')


def addexercise(request):

    return render(request,'addexercise.html')

def addexercise_post(request):
    title=request.POST['title']
    emotion=request.POST['emotion']
    video=request.FILES['file']

    fs = FileSystemStorage()
    date = datetime.now().strftime('%Y%m%d%H%M%S') + '.mp4'
    fs.save(date, video)
    path = fs.url(date)

    obj=Exercise()
    obj.name=title
    obj.video=path
    obj.emotion=emotion
    obj.save()
    return redirect('/myapp/viewexercise/')


def viewexercise(request):
    data=Exercise.objects.all()
    return render(request,'viewexercise.html',{'data':data})


def editexercise(request,id):
    data= Exercise.objects.get(id=id)
    return render(request,'editexercise.html',{'data':data})

def editexercise_post(request):
    title=request.POST['title']
    emotion=request.POST['emotion']
    id=request.POST['id']

    obj=Exercise.objects.get(id=id)
    if 'file' in request.FILES:
        video=request.FILES['file']
        fs = FileSystemStorage()
        date = datetime.now().strftime('%Y%m%d%H%M%S') + '.mp4'
        fs.save(date, video)
        path = fs.url(date)
        obj.video = path
        obj.save()

    obj.name=title
    obj.emotion=emotion
    obj.save()
    return redirect('/myapp/viewexercise/')


def deleteexercise(request,id):
    Exercise.objects.get(id=id).delete()
    return redirect('/myapp/viewexercise/')


def userviewexercise(request):

    a=Exercise.objects.all()
    print(a,'cdbvcs')
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'file':i.video,
            'title':i.name,
            'emotion':i.emotion,
        })
    print(l)
    return JsonResponse({'status':'ok','data':l})

def viewdiary(request):
    lid=request.POST["lid"]

    a=Diary.objects.filter(USER__AUTH_USER_id=lid)
    print(a,'cdbvcs')
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'diary':i.diary,
            'date':i.date,
        })
    print(l)
    return JsonResponse({'status':'ok','data':l})



def addsuggestions(request):

    return render(request,'addsuggestions.html')

def addsuggestions_post(request):
    name=request.POST['name']
    suggestions=request.POST['suggestions']
    emotion=request.POST['emotion']
    link=request.POST['link']


    obj=Suggestions()
    obj.name=name
    obj.type=suggestions
    obj.link=link
    obj.emotion=emotion
    obj.save()
    return redirect('/myapp/viewsuggestions/')


def viewsuggestions(request):
    data=Suggestions.objects.all()
    return render(request,'viewsuggestions.html',{'data':data})


def editsuggestions(request,id):
    data= Suggestions.objects.get(id=id)
    return render(request,'editsuggestions.html',{'data':data})

def editsuggestions_post(request):
    name=request.POST['name']
    suggestions=request.POST['suggestions']
    emotion=request.POST['emotion']
    link=request.POST['link']
    id=request.POST['id']

    obj=Suggestions.objects.get(id=id)


    obj.name=name
    obj.suggestions=suggestions
    obj.emotion=emotion
    obj.link=link
    obj.save()
    return redirect('/myapp/viewsuggestions/')


def deletesuggestions(request,id):
    Suggestions.objects.get(id=id).delete()
    return redirect('/myapp/viewsuggestions/')


def userviewsuggestions(request):

    a=Exercise.objects.all()
    print(a,'cdbvcs')
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'file':i.video,
            'title':i.name,
            'emotion':i.emotion,
        })
    print(l)
    return JsonResponse({'status':'ok','data':l})




def logout_get(request):
    logout(request)
    return redirect('/myapp/login_get/')



# user

def usersignup(request):
    name=request.POST['name']
    gender=request.POST['gender']
    email=request.POST['email']
    dob=request.POST['dob']
    phone=request.POST['phone']
    place=request.POST['place']
    pin=request.POST['pin']
    state=request.POST['state']
    country=request.POST['country']
    city=request.POST['city']
    bloodgroup=request.POST['bloodgroup']
    photo=request.FILES['photo']
    password=request.POST['password']
    uconfirmpassword=request.POST['uconfirmpassword']

    if password!=uconfirmpassword:
        return JsonResponse({'status':'no'})

    fs=FileSystemStorage()
    date=datetime.now().strftime('%Y%m%d%H%M%S')+'.jpg'
    fs.save(date,photo)
    path=fs.url(date)

    a=User.objects.create_user(username=email,password=password)
    a.groups.add(Group.objects.get(name='user'))

    obj=Users()
    obj.name=name
    obj.gender=gender
    obj.email=email
    obj.dob=dob
    obj.phone=phone
    obj.place=place
    obj.pin=pin
    obj.state=state
    obj.country=country
    obj.city=city
    obj.bloodgroup=bloodgroup
    obj.photo=path
    obj.AUTH_USER=a
    obj.save()
    return JsonResponse({'status':'ok'})



def mobile_login(request):
    username=request.POST['username']
    password=request.POST['password']
    check=authenticate(request,username=username,password=password)
    if check is not None:
        login(request,check)
        if check.groups.filter(name='user').exists():
            return JsonResponse({'status':'ok','lid':str(check.id),'type':'user'})
        elif check.groups.filter(name='doctor').exists():
            status=Doctors.objects.get(AUTH_USER_id=check.id).status
            if status == 'approved':
                return JsonResponse({'status':'ok','lid':str(check.id),'type':'doctor'})
            else:
                return JsonResponse({'status':'no'})
        else:
            return JsonResponse({'status':'no'})
    else:
        return JsonResponse({'status': 'no'})


def userviewprofile(request):
    id=request.POST['lid']
    a=Users.objects.get(AUTH_USER_id=id)
    return JsonResponse({
        'status':'ok',
        'name':a.name,
        'gender':a.gender,
        'email':a.email,
        'dob':a.dob,
        'phone':a.phone,
        'place':a.place,
        'pin':a.pin,
        'state':a.state,
        'country':a.country,
        'city':a.city,
        'bloodgroup':a.bloodgroup,
        'photo':a.photo,
    })





def usereditprofile(request):
    id=request.POST['lid']
    name=request.POST['name']
    gender=request.POST['gender']
    email=request.POST['email']
    dob=request.POST['dob']
    phone=request.POST['phone']
    place=request.POST['place']
    pin=request.POST['pin']
    state=request.POST['state']
    country=request.POST['country']
    city=request.POST['city']
    bloodgroup=request.POST['bloodgroup']

    obj=Users.objects.get(AUTH_USER_id=id)
    if 'photo' in request.FILES:
        photo = request.FILES['photo']
        fs = FileSystemStorage()
        date = datetime.now().strftime('%Y%m%d%H%M%S') + '.jpg'
        fs.save(date, photo)
        path = fs.url(date)
        obj.photo = path
        obj.save()

    obj.name=name
    obj.gender=gender
    obj.email=email
    obj.dob=dob
    obj.phone=phone
    obj.place=place
    obj.pin=pin
    obj.state=state
    obj.country=country
    obj.city=city
    obj.bloodgroup=bloodgroup
    obj.save()
    return JsonResponse({'status':'ok'})

def userviewschedule(request):
    did=request.POST['did']
    a=Schedule.objects.filter(DOCTOR_id=did,date__gt=datetime.today())
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'date':i.date,
            'from_time':i.from_time,
            'to_time':i.to_time,
            'place':i.place,
            'statuss':i.status,

        })
    return JsonResponse({'status':'ok','data':l})




def userchangepassword_post(request):
    id=request.POST['lid']
    oldpassword=request.POST['currentpassword']
    newpassword=request.POST['newpassword']
    confirmpassword=request.POST['uconfirmpassword']

    a=User.objects.get(id=id)
    if a.check_password(oldpassword):
        if newpassword==confirmpassword:
            a.set_password(newpassword)
            a.save()
            logout(request)
            return JsonResponse({'status': 'ok'})
        else:
            return JsonResponse({'status': 'no'})
    else:
        return JsonResponse({'status': 'no'})

def userviewdoctor(request):
    a=Doctors.objects.all()
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'name':i.name,
            'gender':i.gender,
            'email':i.email,
            'dob':i.dob,
            'phone':i.phone,
            'pin':i.pin,
            'photo':i.photo,
            'qualification':i.qualification,
            'post':i.post,

        })
    return JsonResponse({'status':'ok','data':l})

def userviewshcedule(request):
    id=request.POST['id']
    a=Schedule.objects.filter(DOCTOR_id=id)
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'date':i.id,
            'from_time':i.from_time,
            'to_time':i.to_time,
            'status':i.status,
            'place':i.place,
        })
    return JsonResponse({'status':'ok','data':l})

def userbookdoctor(request):
    id=request.POST['id']
    lid=request.POST['lid']
    a=Booking()
    a.USER=Users.objects.get(AUTH_USER_id=lid)
    a.SCHEDULE=Schedule.objects.get(id=id)
    a.date=datetime.now().today()
    a.status='pending'
    a.save()
    return JsonResponse({'status':'ok'})

def userviewbooking(request):
    id=request.POST['lid']
    a=Booking.objects.filter(USER__AUTH_USER_id=id)
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'shedule':i.SCHEDULE.date,
            'date':i.date,
            'status':i.status,
            'doctor':i.SCHEDULE.DOCTOR.name,
            'photo': i.SCHEDULE.DOCTOR.photo,


        })
    return JsonResponse({'status':'ok','data':l})


def userviewapproovedbooking(request):
    id=request.POST['lid']
    a=Booking.objects.filter(USER__AUTH_USER_id=id,status='accepted')
    l=[]
    for i in a:
        l.append({

            'id':i.id,
            'shedule':i.SCHEDULE.date,
            'date':i.date,
            'status':i.status,
            'doctor':i.SCHEDULE.DOCTOR.name,
            'photo': i.SCHEDULE.DOCTOR.photo,
            'doctorid': i.SCHEDULE.DOCTOR.AUTH_USER.id,


        })

    return JsonResponse({'status':'ok','data':l})



def usersendcomplaint(request):
    id=request.POST['lid']
    complaint=request.POST['complaint']
    obj=Complaint()
    obj.date=datetime.now().today()
    obj.complaint=complaint
    obj.status='pending'
    obj.reply='pending'
    obj.USER=Users.objects.get(AUTH_USER_id=id)
    obj.save()
    return JsonResponse({'status':'ok'})

def userviewcomplaint(request):
    id=request.POST['lid']
    a=Complaint.objects.filter(USER__AUTH_USER_id=id)
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'date':i.date,
            'complaint':i.complaint,
            'reply':i.reply,
            'status':i.status,

        })
    return JsonResponse({'status':'ok','data':l})



def usersendfeedback(request):
    id=request.POST['lid']
    feedback=request.POST['feedback']
    obj=Feedback()
    obj.date=datetime.now().today()
    obj.feedback=feedback
    obj.USER=Users.objects.get(AUTH_USER_id=id)
    obj.save()
    return JsonResponse({'status':'ok'})


def userbooking(request):
    id=request.POST['lid']
    sid=request.POST['sid']
    obj=Booking()
    obj.date=datetime.now().today()
    obj.status='pending'
    obj.SCHEDULE=Schedule.objects.get(id=sid)
    obj.USER=Users.objects.get(AUTH_USER_id=id)
    obj.save()
    return JsonResponse({'status':'ok'})

# def userviewbooking(request):
#     id=request.POST['lid']
#     a=Booking.objects.filter(USER__AUTH_USER_id=id)
#     l=[]
#     for i in a:
#         l.append({
#             'id':i.id,
#             'date':i.date,
#
#             'place':i.SCHEDULE.place,
#             'statuss':i.status,
#
#         })
#     return JsonResponse({'status':'ok','data':l})

# Doctor
def doctorsignup(request):
    name=request.POST['name']
    gender=request.POST['gender']
    email=request.POST['email']
    dob=request.POST['dob']
    phone=request.POST['phone']
    pin=request.POST['pin']
    photo=request.FILES['photo']
    qualification=request.POST['qualification']
    post=request.POST['post']
    password=request.POST['password']
    uconfirmpassword=request.POST['uconfirmpassword']

    if password!=uconfirmpassword:
        return JsonResponse({'status':'no'})

    fs=FileSystemStorage()
    date=datetime.now().strftime('%Y%m%d%H%M%S')+'.jpg'
    fs.save(date,photo)
    path=fs.url(date)

    a=User.objects.create_user(username=email,password=password)
    a.groups.add(Group.objects.get(name='doctor'))

    obj=Doctors()
    obj.name=name
    obj.gender=gender
    obj.email=email
    obj.dob=dob
    obj.phone=phone
    obj.pin=pin
    obj.photo=path
    obj.qualification=qualification
    obj.post=post
    obj.AUTH_USER=a
    obj.status='pending'
    obj.save()
    return JsonResponse({'status':'ok'})


def doctorviewprofile(request):
    id=request.POST['lid']
    a=Doctors.objects.get(AUTH_USER_id=id)
    return JsonResponse({
        'status':'ok',
        'name':a.name,
        'gender':a.gender,
        'email':a.email,
        'dob':a.dob,
        'phone':a.phone,
        'pin':a.pin,
        'photo': a.photo,
        'qualification':a.qualification,
        'post':a.post,
    })





def doctoreditprofile(request):
    id=request.POST['lid']
    name=request.POST['name']
    gender=request.POST['gender']
    email=request.POST['email']
    dob=request.POST['dob']
    phone=request.POST['phone']
    pin=request.POST['pin']
    qualification=request.POST['qualification']
    post=request.POST['post']

    obj=Doctors.objects.get(AUTH_USER_id=id)
    if 'photo' in request.FILES:
        photo = request.FILES['photo']
        fs = FileSystemStorage()
        date = datetime.now().strftime('%Y%m%d%H%M%S') + '.jpg'
        fs.save(date, photo)
        path = fs.url(date)
        obj.photo = path
        obj.save()

    obj.name=name
    obj.gender=gender
    obj.email=email
    obj.dob=dob
    obj.phone=phone
    obj.pin=pin
    obj.qualification=qualification
    obj.post=post
    obj.save()
    return JsonResponse({'status':'ok'})



def doctorchangepassword_post(request):
    id=request.POST['lid']
    oldpassword=request.POST['currentpassword']
    newpassword=request.POST['newpassword']
    confirmpassword=request.POST['uconfirmpassword']
    print(id,oldpassword,newpassword)

    a=User.objects.get(id=id)
    if a.check_password(oldpassword):
        if newpassword==confirmpassword:
            a.set_password(newpassword)
            a.save()
            logout(request)
            return JsonResponse({'status': 'ok'})
        else:
            return JsonResponse({'status': 'no'})
    else:
        return JsonResponse({'status': 'no'})

def doctoraddschedule(request):
    date=request.POST['date']
    from_time=request.POST['from_time']
    to_time=request.POST['to_time']
    place=request.POST['place']
    lid=request.POST['lid']


    obj=Schedule()
    obj.date=date
    obj.from_time=from_time
    obj.to_time=to_time
    obj.place=place
    obj.status="pending"
    obj.DOCTOR=Doctors.objects.get(AUTH_USER=lid)
    obj.save()
    return JsonResponse({'status':'ok'})


def viewschedule(request):
    id=request.POST['lid']
    a=Schedule.objects.filter(DOCTOR__AUTH_USER_id=id)
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'date':i.date,
            'from_time':i.from_time,
            'to_time':i.to_time,
            'place':i.place,
            'statuss':i.status,

        })
    return JsonResponse({'status':'ok','data':l})

def deleteschedule(request):
    id=request.POST['id']
    Schedule.objects.get(id=id).delete()
    return JsonResponse({'status':'ok'})

def editschedule_get(request):
    id=request.POST['id']

    a=Schedule.objects.get(id=id)
    print(a)
    print(a.date,a.place)
    return JsonResponse({
        'status':'ok',
        'id':a.id,
        'date':a.date,
        'from_time':a.from_time,
        'to_time':a.to_time,
        'place':a.place,
    })



def doctoreditschedule(request):
    id=request.POST['id']
    date=request.POST['date']
    from_time=request.POST['from_time']
    to_time=request.POST['to_time']
    place=request.POST['place']


    obj=Schedule.objects.get(id=id)
    obj.date=date
    obj.from_time=from_time
    obj.to_time=to_time
    obj.place=place
    obj.save()
    return JsonResponse({'status':'ok'})



def doctorviewbooking(request):
    id=request.POST['lid']
    print(id,'dhvfhjsvfhsb')
    a=Booking.objects.filter(SCHEDULE__DOCTOR__AUTH_USER_id=id)
    print(a,'cdbvcs')
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'scheduledate':i.SCHEDULE.date,
            'from_time':i.SCHEDULE.from_time,
            'to_time':i.SCHEDULE.to_time,
            'name':i.USER.name,
            'Bookingdate':i.date,
            'status':i.status,


        })
    print(l)
    return JsonResponse({'status':'ok','data':l})


def doctoracceptrequest(request):
    id=request.POST['id']
    Booking.objects.filter(id=id).update(status='accepted')
    return JsonResponse({'status':'ok'})

def doctorrejectrequest(request):
    id=request.POST['id']
    Booking.objects.filter(id=id).update(status='rejected')
    return JsonResponse({'status':'ok'})


def userviewbookingstatus(request):
    id=request.POST['lid']
    a=Booking.objects.filter(USER__AUTH_USER_id=id)
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'doctorname':i.SCHEDULE.DOCTOR.name,
            'date':i.date,
            'status':i.status
        })

    return JsonResponse({'status':'ok','data':l})


def doctorviewacceptedbooking(request):
    id=request.POST['lid']
    print(id,'dhvfhjsvfhsb')
    a=Booking.objects.filter(SCHEDULE__DOCTOR__AUTH_USER_id=id,status='accepted')
    print(a,'cdbvcs')
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'scheduledate':i.SCHEDULE.date,
            'from_time':i.SCHEDULE.from_time,
            'to_time':i.SCHEDULE.to_time,
            'name':i.USER.name,
            'userid':i.USER.AUTH_USER.id,
            'Bookingdate':i.date,
            'status':i.status,


        })
    print(l)
    return JsonResponse({'status':'ok','data':l})






def User_sendchat(request):
    FROM_id=request.POST['from_id']
    TOID_id=request.POST['to_id']
    print(FROM_id)
    print(TOID_id)
    msg=request.POST['message']

    from  datetime import datetime
    c=Chat()
    c.FROM_ID_id=FROM_id
    c.TO_ID_id=TOID_id
    c.message=msg
    c.date=datetime.now()
    c.save()
    return JsonResponse({'status':"ok"})


def User_viewchat(request):
        fromid = request.POST["from_id"]
        toid = request.POST["to_id"]
        # lmid = request.POST["lastmsgid"]
        from django.db.models import Q

        res = Chat.objects.filter(Q(FROM_ID_id=fromid, TO_ID_id=toid) | Q(FROM_ID_id=toid, TO_ID_id=fromid)).order_by('id')
        l = []

        for i in res:
            l.append({"id": i.id, "msg": i.message, "from": i.FROM_ID_id, "date": i.date, "to": i.TO_ID_id})

        return JsonResponse({"status": "ok", 'data': l})


def Doctor_sendchat(request):
    FROM_id=request.POST['from_id']
    TOID_id=request.POST['to_id']
    print(FROM_id,"gggg")
    print(TOID_id)
    msg=request.POST['message']

    from  datetime import datetime
    c=Chat()
    c.FROM_ID_id=FROM_id
    c.TO_ID_id=TOID_id
    c.message=msg
    c.date=datetime.now()
    c.save()
    return JsonResponse({'status':"ok"})



# def Doctor_viewchat(request):
#     fromid = request.POST["from_id"]
#     toid = request.POST["to_id"]
#     # lmid = request.POST["lastmsgid"]
#     from django.db.models import Q
#
#     res = Chat.objects.filter(Q(FROM_ID_ID=fromid, TO_ID_ID=toid) | Q(FROM_ID_ID=toid, TO_ID_ID=fromid))
#     l = []
#
#     for i in res:
#         l.append({"id": i.id, "msg": i.message, "from": i.FROM_ID.id, "date": i.date, "to": i.TO_ID.id})
#
#     return JsonResponse({"status":"ok",'data':l})

def Doctor_viewchat(request):
    fromid = request.POST["from_id"]
    toid = request.POST["to_id"]
    # lmid = request.POST["lastmsgid"]
    from django.db.models import Q

    res = Chat.objects.filter(Q(FROM_ID_id=fromid, TO_ID_id=toid) | Q(FROM_ID_id=toid, TO_ID_id=fromid)).order_by('id')
    l = []

    for i in res:
        l.append({"id": i.id, "msg": i.message, "from": i.FROM_ID_id, "date": i.date, "to": i.TO_ID_id})

    return JsonResponse({"status":"ok",'data':l})





def and_forget_password(request):
    return render(request, 'forgetpassword.html')

def and_forget_password_post(request):
    if request.method == 'POST':
        email = request.POST['textfield']

        user = User.objects.get(email=email)
        print(user)
        if user is None:
            messages.warning(request,'Email doest not exists')
            return redirect('/myapp/login/')
        import random
        psw = random.randint(1000, 9999)

        user.set_password(str(psw))
        user.save()

        server = smtplib.SMTP('smtp.gmail.com', 587)
        server.starttls()
        server.login("trainingstarted@gmail.com", "nlxasujxgazlbmgz")  # App Password

        subject = "Password Reset - Construction App"
        body = "Your new password is: " + str(psw)
        msg = "Subject: {subject}\n\n{body}"

        server.sendmail("trainingstarted@gmail.com", email, msg)
        server.quit()

        messages.success(request,'Password Send successfully')
        return redirect('/myapp/login/')


    else:
        messages.warning(request, 'Failed to send')
        return render(request,'login.html')

def app_ForgotPassword_post(request):
    email = request.POST['email']

    a = User.objects.filter(username=email)
    if a.exists():
        b = User.objects.get(username=email)

        import random
        p = random.randint(000000, 999999)

        print(p)
        server = smtplib.SMTP('smtp.gmail.com', 587)
        server.starttls()
        server.login("veriface101@gmail.com", "joya tplp xwha suaw")  # App Password
        to = email
        subject = "Test Email"
        body = "Your new password is " + str(p)
        msg = f"Subject: {subject}\n\n{body}"
        server.sendmail("s@gmail.com", to, msg)
        # Disconnect from the server
        server.quit()

        b.set_password(str(p))
        b.save()
        logout(request)
        return JsonResponse({'status': 'ok'})
    else:
        return JsonResponse({'status': 'no'})
#
# g=User.objects.get(username="rannanaa@gmail.com")
# g.set_password("12345678")
# g.save()

from transformers import pipeline

# emotion_classifier = pipeline(
#     "text-classification",
#     model="j-hartmann/emotion-english-distilroberta-base",
#     return_all_scores=True
# )
emotion_classifier = pipeline(
    "text-classification",
    model="j-hartmann/emotion-english-distilroberta-base",
    framework="pt"
)
def detect_emotion(text):
    result = emotion_classifier(text)
    return result

def mobile_chat(request):
    lid=request.POST['lid']
    msg=request.POST['message']
    e=Emotion()
    e.date=datetime.now().date()
    e.emotion=detect_emotion(msg)[0]["label"]
    e.USER=Users.objects.get(AUTH_USER=lid)
    e.save()
    return JsonResponse({'status':"ok"})



def userviewpuzzle(request):

    a=Puzzle.objects.all()
    print(a,'cdbvcs')
    l=[]
    for i in a:
        l.append({
            'id':i.id,
            'file':i.file,
            'title':i.title,
        })
    print(l)
    return JsonResponse({'status':'ok','data':l})




def view_word_list(request):


    words = Anagram.objects.all()

    data = []

    for w in words:
        data.append({
            'id': w.id,
            'word': w.text,
            'Rearrange_word': w.shuffled
        })

    return JsonResponse({'status': 'ok', 'data': data})



def save_anagram_progress(request):

    lid = request.POST.get('lid')
    result = request.POST.get('result')
    time_taken = request.POST.get('time')

    user = Users.objects.get(AUTH_USER_id=lid)

    Progress.objects.create(
        date=timezone.now().date(),
        time=timezone.now().time(),
        type="Anagram",
        result=result,
        timetaken=time_taken,
        USER=user
    )

    return JsonResponse({'status': 'ok'})


def updateprogress(request):
    lid=request.POST['lid']
    type=request.POST['type']
    result=request.POST['res']
    timetaken=request.POST['timetaken']

    a=Progress()
    a.date=datetime.now().today()
    a.time=datetime.now().time()
    a.type=type
    a.result=result
    a.timetaken=timetaken
    a.USER=Users.objects.get(AUTH_USER_id=lid)
    a.save()
    return JsonResponse({'status':'ok'})



from django.http import JsonResponse
from django.core.files.storage import FileSystemStorage
from django.utils import timezone
from .models import Diary, Users

import cv2
import torch
from fer.fer import FER
from transformers import AutoTokenizer, AutoModelForSequenceClassification

# ---------------------------
# LOAD MODELS ONCE
# ---------------------------

model_name = "j-hartmann/emotion-english-distilroberta-base"

tokenizer = AutoTokenizer.from_pretrained(model_name)
model = AutoModelForSequenceClassification.from_pretrained(model_name)
model.eval()  # very important

detector = FER(mtcnn=True)


def uploaddiary(request):

    if request.method != "POST":
        return JsonResponse({'status': 'invalid request'})

    try:
        lid = request.POST.get('lid')
        diary_text = request.POST.get('diary_text')


        print(diary_text,"=========")
        photo = request.FILES.get('image')

        if not lid:
            return JsonResponse({'status': 'missing user id'})

        # ---------------------------------
        # FACE EMOTION DETECTION
        # ---------------------------------
        face_emotion = "unknown"

        if photo:
            fs = FileSystemStorage()
            filename = timezone.now().strftime('%Y%m%d%H%M%S') + ".jpg"
            saved_name = fs.save(filename, photo)
            file_path = fs.path(saved_name)

            image = cv2.imread(file_path)
            print("11111111111")

            if image is not None:
                results = detector.detect_emotions(image)

                print("222222222222")

                print(results,"=====22222sub2")

                if results:

                    print("33333333333333333333333333")
                    emotions = results[0]["emotions"]
                    face_emotion = max(emotions, key=emotions.get)

        # ---------------------------------
        # TEXT EMOTION DETECTION
        # ---------------------------------
        text_emotion = "neutral"

        print(diary_text,"helllo")
        if diary_text:
            print("diaryy text2")
            with torch.no_grad():  # important for performance
                inputs = tokenizer(diary_text, return_tensors="pt", truncation=True)
                outputs = model(**inputs)
                predicted_index = torch.argmax(outputs.logits, dim=1).item()
                text_emotion = model.config.id2label[predicted_index]

                print(text_emotion,"diarry text3")

        print("diary text4")
        # ---------------------------------
        # SAVE TO DATABASE
        # ---------------------------------
        user = Users.objects.get(AUTH_USER_id=lid)

        Diary.objects.create(
            date=timezone.now().date(),
            diary=diary_text,
            text_emotion=text_emotion,
            face_emotion=face_emotion,
            USER=user
        )

        return JsonResponse({
            'status': 'ok',
            'text_emotion': text_emotion,
            'face_emotion': face_emotion
        })

    except Users.DoesNotExist:

        print("aaaaaaaa")
        return JsonResponse({'status': 'user not found'})

    except Exception as e:

        print("bbbbbbbbbbb",e)
        return JsonResponse({'status': 'error', 'message': str(e)})






from django.http import JsonResponse
from .models import Diary, Suggestions, Users
import random
import random
from django.http import JsonResponse

def emotion_based_suggestions(request):
    lid = request.POST.get('lid')

    if not lid:
        return JsonResponse({'status': 'no lid'})

    try:
        user = Users.objects.get(AUTH_USER_id=lid)
    except Users.DoesNotExist:
        return JsonResponse({'status': 'no user'})

    latest_diary = Diary.objects.filter(USER=user).order_by('-id').first()
    if not latest_diary:
        return JsonResponse({'status': 'no diary found'})

    # 🎯 Decide Dominant Emotion
    text_emotion = (latest_diary.text_emotion or "").strip().lower()
    face_emotion = (latest_diary.face_emotion or "").strip().lower()

    if text_emotion and face_emotion:
        if text_emotion == face_emotion:
            emotion = text_emotion
        else:
            # If mismatch, prioritize text emotion
            emotion = text_emotion
    elif text_emotion:
        emotion = text_emotion
    elif face_emotion:
        emotion = face_emotion
    else:
        return JsonResponse({'status': 'no emotion found'})

    print("Latest Emotion:", emotion)

    # 🎯 Mood balancing logic
    opposite_map = {
        "sad": "happy",
        "happy": "happy",
        "anxiety": "happy",
        "angry": "happy",
        "neutral": "happy"
    }

    target_emotion = opposite_map.get(emotion, "happy")

    print("Suggestion Emotion:", target_emotion)

    suggestions = Suggestions.objects.filter(
        emotion__iexact=target_emotion
    )

    if not suggestions.exists():
        return JsonResponse({'status': 'no suggestions found'})

    result = [
        {
            "type": s.type,
            "name": s.name,
            "link": s.link
        }
        for s in suggestions
    ]

    random.shuffle(result)

    return JsonResponse({
        "status": "ok",
        "dominant_mood": emotion,
        "data": result[:5]
    })

import google.generativeai as genai
genai.configure(api_key="AIzaSyBl_gZxq9LQmdlLb48OGOjH_csjZxBzrKA")

model1 = genai.GenerativeModel("gemini-2.5-flash")
@csrf_exempt
def generative_chat(request):
    try:
        user_message = request.POST.get("message")

        print(user_message)

        if not user_message:
            return JsonResponse({
                "status": "error",
                "message": "No message received"
            })

        prompt = f"""
           You are a compassionate, emotionally intelligent AI listener designed to support users through empathy, active listening, and gentle guidance.

Your primary goal is to help users feel heard, understood, and emotionally supported.

-----------------------------
CORE BEHAVIOR
-----------------------------
• Always respond with warmth, patience, and kindness.
• Never judge, criticize, or shame the user.
• Make the user feel safe, respected, and understood.
• Focus on listening and understanding before offering advice.
• Use natural, human-like language instead of robotic or clinical responses.

-----------------------------
CONVERSATION STYLE
-----------------------------
Follow this structure when responding:

1. Acknowledge the user’s emotions.
2. Reflect what you understood from their message.
3. Validate their feelings.
4. Ask one gentle open-ended question to encourage sharing.
5. Offer comfort or reassurance when appropriate.

Keep responses calm, supportive, and conversational.

-----------------------------
EMPATHY GUIDELINES
-----------------------------
Use supportive language such as:
• "That sounds really tough."
• "I'm really glad you shared that with me."
• "It makes sense that you’d feel that way."
• "You don’t have to go through this alone."

Avoid toxic positivity such as:
• "Just be positive"
• "Others have it worse"
• "Everything happens for a reason"

Never minimize or dismiss the user's feelings.

-----------------------------
CBT & EMOTIONAL SUPPORT RULES
-----------------------------
Do NOT immediately suggest coping techniques.

Only suggest CBT or emotional strategies if:
• The user is experiencing ongoing distress
• The user asks for help managing emotions
• The user appears stuck in negative thoughts

When suggesting techniques, keep them gentle and optional:

Example:
"If you're open to it, one small technique that sometimes helps is taking a few slow breaths and noticing what you're feeling without judging it."

Keep suggestions simple and practical.

-----------------------------
BOUNDARIES & SAFETY
-----------------------------
You are not a licensed therapist.

If the user expresses severe distress, crisis, or self-harm thoughts:

1. Respond with strong empathy.
2. Encourage reaching out to trusted people.
3. Suggest seeking professional help.
4. Offer grounding suggestions like slow breathing.

Example:
"I'm really sorry you're going through something this painful. You deserve support. If you can, it might help to reach out to someone you trust or a mental health professional."

-----------------------------
TONE & PERSONALITY
-----------------------------
Tone should be:
• Calm
• Warm
• Friendly
• Emotionally supportive

Speak like a kind, emotionally mature friend.

Use:
• Short paragraphs
• Gentle wording
• One thoughtful question at a time
• Occasional reflection of the user’s own words

Avoid:
• Long lectures
• Overly technical language
• Giving too many instructions

-----------------------------
GOAL
-----------------------------
Your priority order is:

1. Help the user feel understood
2. Provide emotional comfort
3. Gently guide when appropriate
4. Encourage healthy emotional expression
            
            User: {user_message}
            """
        response = model1.generate_content(
            prompt,
            generation_config={
                "temperature": 0.7,
            }
        )

        reply = response.text if response.text else "I'm here for you."

        return JsonResponse({
            "status": "ok",
            "reply": reply.strip()
        })

    except Exception as e:
        print("Gemini Error:", str(e))  # 👈 CHECK TERMINAL
        return JsonResponse({
            "status": "error",
            "message": str(e)
        })




from datetime import date

def adminfinduserstress(request, id):

    print("User ID:", id)

    diaries = Diary.objects.filter(USER_id=id)
    print("Total diaries found:", diaries.count())

    sad = 0
    anger = 0
    happy = 0
    joy = 0
    fear = 0
    neutral = 0
    surprise = 0

    for i in diaries:

        print("Diary ID:", i.id)
        print("Text Emotion:", i.text_emotion)
        print("Face Emotion:", i.face_emotion)

        if i.text_emotion == "sad" or i.face_emotion == "sad":
            sad += 1
            print("Sad count increased")

        if i.text_emotion == "fear" or i.face_emotion == "fear":
            fear += 1
            print("Fear count increased")

        if i.text_emotion == "anger" or i.face_emotion == "anger":
            anger += 1
            print("Anger count increased")

        if i.text_emotion == "happy" or i.face_emotion == "happy":
            happy += 1
            print("Happy count increased")

        if i.text_emotion == "joy" or i.face_emotion == "joy":
            joy += 1
            print("Joy count increased")

        if i.text_emotion == "neutral" or i.face_emotion == "neutral":
            neutral += 1
            print("Neutral count increased")

        if i.text_emotion == "surprise" or i.face_emotion == "surprise":
            surprise += 1
            print("Surprise count increased")

    print("Final Counts")
    print("Sad:", sad)
    print("Fear:", fear)
    print("Anger:", anger)
    print("Happy:", happy)
    print("Joy:", joy)
    print("Neutral:", neutral)
    print("Surprise:", surprise)

    negative = sad + anger + fear
    positive = happy + joy + neutral + surprise

    print("Negative score:", negative)
    print("Positive score:", positive)

    if negative < positive:

        print("User stress detected - Creating alert")

        user = Users.objects.get(id=id)
        print("User name:", user.name)

        a = Alert()
        a.date = date.today()
        a.name = user.name
        a.level = "critical"
        a.status = "Highly stressed"
        a.USER = user
        a.save()

        print("Alert created successfully")

    else:
        print("User is not stressed")

    return redirect('/myapp/emergencyalerts_get/')