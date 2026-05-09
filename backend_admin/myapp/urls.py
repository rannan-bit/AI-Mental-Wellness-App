"""
URL configuration for ai_mentalwellness project.

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/6.0/topics/http/urls/
Examples:
Function views
    1. Add an import:  from my_app import views
    2. Add a URL to urlpatterns:  path('', views.home, name='home')
Class-based views
    1. Add an import:  from other_app.views import Home
    2. Add a URL to urlpatterns:  path('', Home.as_view(), name='home')
Including another URLconf
    1. Import the include() function: from django.urls import include, path
    2. Add a URL to urlpatterns:  path('blog/', include('blog.urls'))
"""
from django.contrib import admin
from django.urls import path

from myapp import views

urlpatterns = [
   path('login_get/',views.login_get),
   path('adminhome_get/',views.adminhome_get),
   path('login_post/',views.login_post),
   path('changepassword_get/',views.changepassword_get),
   path('changepassword_post/',views.changepassword_post),
   path('sendreply_get/',views.sendreply_get),
   path('viewapproveddoctor_get/',views.viewapproveddoctor_get),
   path('viewcomplaint_get/',views.viewcomplaint_get),
   path('viewdoctor_get/',views.viewdoctor_get),
   path('logout_get/',views.logout_get),
   path('viewuser_get/',views.viewuser_get),
   path('viewfeedback_get/',views.viewfeedback_get),
   path('emergencyalerts_get/',views.emergencyalerts_get),
   path('viewrejecteddoctor_get/',views.viewrejecteddoctor_get),
   path('adminapproveddoctor/<id>',views.adminapproveddoctor),
   path('adminrejecteddoctor/<id>',views.adminrejecteddoctor),
   path('editpuzzle_get/<id>',views.editpuzzle_get),
   path('deleteanagram/<id>',views.deleteanagram),
   path('deletepuzzle/<id>',views.deletepuzzle),
   path('addanagram_get/',views.addanagram_get),
   path('anagram_post/',views.anagram_post),
   path('addpuzzle_get/',views.addpuzzle_get),
   path('addpuzzle_post/',views.addpuzzle_post),
   path('viewanagram/',views.viewanagram),
   path('viewpuzzle/',views.viewpuzzle),
   path('editpuzzle_post/',views.editpuzzle_post),
   path('and_forget_password/',views.and_forget_password),
   path('app_ForgotPassword_post/',views.app_ForgotPassword_post),
   path('mobile_chat/',views.mobile_chat),
   path('addexercise/',views.addexercise),
   path('viewexercise/',views.viewexercise),
   path('addexercise_post/',views.addexercise_post),
   path('deleteexercise/<id>',views.deleteexercise),
   path('editexercise/<id>',views.editexercise),
   path('editexercise_post/',views.editexercise_post),
   path('userviewexercise/',views.userviewexercise),
   path('addsuggestions/',views.addsuggestions),
   path('addsuggestions_post/',views.addsuggestions_post),
   path('viewsuggestions/',views.viewsuggestions),
   path('editsuggestions/<id>',views.editsuggestions),
   path('editsuggestions_post/',views.editsuggestions_post),
   path('deletesuggestions/<id>',views.deletesuggestions),
   path('userviewsuggestions/',views.userviewsuggestions),



   path('usersignup/',views.usersignup),
   path('mobile_login/',views.mobile_login),
   path('userviewprofile/',views.userviewprofile),
   path('usereditprofile/',views.usereditprofile),
   path('userchangepassword_post/',views.userchangepassword_post),
   path('userviewdoctor/',views.userviewdoctor),
   path('userviewshcedule/',views.userviewshcedule),
   path('userbookdoctor/',views.userbookdoctor),
   path('userviewbooking/',views.userviewbooking),
   path('usersendcomplaint/',views.usersendcomplaint),
   path('userviewcomplaint/',views.userviewcomplaint),
   path('usersendfeedback/',views.usersendfeedback),
   path('userviewschedule/',views.userviewschedule),
   path('generative_chat/',views.generative_chat),
   path('userbooking/',views.userbooking),
   path('userviewbookingstatus/',views.userviewbookingstatus),
   path('User_sendchat/',views.User_sendchat),
   path('User_viewchat/',views.User_viewchat),
   path('userviewapproovedbooking/',views.userviewapproovedbooking),
   path('userviewpuzzle/',views.userviewpuzzle),
   path('updateprogress/',views.updateprogress),
   path('save_anagram_progress/',views.save_anagram_progress),
   path('view_word_list/',views.view_word_list),
   path('uploaddiary/',views.uploaddiary),
   path('viewdiary/',views.viewdiary),




   path('doctorsignup/',views.doctorsignup),
   path('doctorviewprofile/', views.doctorviewprofile),
   path('doctorchangepassword_post/', views.doctorchangepassword_post),
   path('doctoreditprofile/', views.doctoreditprofile),
   path('doctoraddschedule/', views.doctoraddschedule),
   path('viewschedule/', views.viewschedule),
   path('deleteschedule/', views.deleteschedule),
   path('editschedule_get/', views.editschedule_get),
   path('doctoreditschedule/', views.doctoreditschedule),
   path('doctorviewbooking/', views.doctorviewbooking),
   path('doctoracceptrequest/', views.doctoracceptrequest),
   path('doctorrejectrequest/', views.doctorrejectrequest),
   path('doctorviewacceptedbooking/', views.doctorviewacceptedbooking),
   path('Doctor_sendchat/', views.Doctor_sendchat),
   path('Doctor_viewchat/', views.Doctor_viewchat),
   path('emotion_based_suggestions/', views.emotion_based_suggestions),
   path('adminfinduserstress/<id>', views.adminfinduserstress),




]
