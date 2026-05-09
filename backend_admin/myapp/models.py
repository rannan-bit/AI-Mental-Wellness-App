from django.db import models
from django.contrib.auth.models import User

# Create your models here.
class Users(models.Model):
    name=models.CharField(max_length=100)
    gender=models.CharField(max_length=100)
    email=models.CharField(max_length=100)
    dob=models.DateField()
    phone=models.CharField(max_length=20)
    place=models.CharField(max_length=100)
    pin=models.CharField(max_length=10)
    state=models.CharField(max_length=100)
    country=models.CharField(max_length=100)
    city=models.CharField(max_length=100)
    bloodgroup=models.CharField(max_length=100)
    photo=models.CharField(max_length=300)
    AUTH_USER=models.OneToOneField(User,on_delete=models.CASCADE)

class Doctors(models.Model):
    name = models.CharField(max_length=100)
    gender = models.CharField(max_length=100)
    email = models.CharField(max_length=100)
    dob = models.DateField()
    phone = models.CharField(max_length=20)
    pin = models.CharField(max_length=10)
    photo = models.CharField(max_length=300)
    qualification=models.CharField(max_length=100)
    status=models.CharField(max_length=100,default='pending')
    post=models.CharField(max_length=100)
    AUTH_USER=models.OneToOneField(User,on_delete=models.CASCADE)


class Feedback(models.Model):
    date=models.DateField()
    feedback=models.CharField(max_length=500)
    USER=models.ForeignKey(Users,on_delete=models.CASCADE)

class Alert(models.Model):
    date=models.DateField()
    name=models.CharField(max_length=100)
    level=models.CharField(max_length=100)
    status=models.CharField(max_length=100)
    USER=models.ForeignKey(Users,on_delete=models.CASCADE)


class Complaint(models.Model):
    date=models.DateField()
    complaint=models.CharField(max_length=500)
    reply=models.CharField(max_length=500)
    status=models.CharField(max_length=100)
    USER=models.ForeignKey(Users,on_delete=models.CASCADE)



class Schedule(models.Model):
    date=models.DateField()
    from_time=models.TimeField()
    to_time=models.TimeField()
    status=models.CharField(max_length=100)
    place=models.CharField(max_length=100)
    DOCTOR=models.ForeignKey(Doctors,on_delete=models.CASCADE)


class Booking(models.Model):
    USER=models.ForeignKey(Users,on_delete=models.CASCADE)
    SCHEDULE=models.ForeignKey(Schedule,on_delete=models.CASCADE)
    date=models.DateField()
    status=models.CharField(max_length=100)

class Puzzle(models.Model):
    title=models.CharField(max_length=100)
    file=models.CharField(max_length=500)

class Anagram(models.Model):
    text=models.CharField(max_length=100)
    shuffled=models.CharField(max_length=100)
    level=models.CharField(max_length=100)


class Progress(models.Model):
    date=models.DateField()
    time=models.TimeField()
    type=models.CharField(max_length=100)
    result=models.CharField(max_length=100)
    timetaken=models.TimeField()
    USER=models.ForeignKey(Users,on_delete=models.CASCADE)




class Chat(models.Model):
    FROM_ID=models.ForeignKey(User,on_delete=models.CASCADE,related_name='from_id')
    TO_ID=models.ForeignKey(User,on_delete=models.CASCADE,related_name='to_id')
    message=models.CharField(max_length=500)
    date=models.DateField()

class Emotion(models.Model):
    emotion=models.CharField(max_length=100)
    date=models.DateField()
    USER=models.ForeignKey(Users,on_delete=models.CASCADE)

class Exercise(models.Model):
    emotion=models.CharField(max_length=200)
    video=models.CharField(max_length=1000)
    name=models.CharField(max_length=200)


class Suggestions(models.Model):
    type=models.CharField(max_length=200)
    name=models.CharField(max_length=1000)
    emotion=models.CharField(max_length=200)
    link=models.CharField(max_length=5000)



class Diary(models.Model):
    diary=models.CharField(max_length=1000)
    face_emotion=models.CharField(max_length=200)
    text_emotion=models.CharField(max_length=200)
    date=models.DateField()
    USER=models.ForeignKey(Users,on_delete=models.CASCADE)