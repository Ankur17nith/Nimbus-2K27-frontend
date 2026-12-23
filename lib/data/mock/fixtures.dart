import 'package:nimbus/data/models/models.dart';

const user = (
  name: 'Aarav Sharma',
  roll: '22BCS045',
  course: 'B.Tech CSE · 5th semester',
  points: 380,
  rank: 12,
  attended: 38,
  clubs: [(name: 'Drone Club', rank: 9), (name: 'Programming Club', rank: 2)],
);
const collegeEmail = 'aarav@nith.ac.in',
    personalEmail = 'aarav.personal@gmail.com',
    club = 'Robotics Club',
    today = 'Sat 20 Dec',
    clock = '10:42 AM',
    venue = 'Main Ground';
const live = Event(
  'showcase',
  'Project Showcase',
  '10:30 AM',
  venue,
  club: club,
  status: Status.live,
);
const schedule = [
  Event(
    'opening',
    'Inauguration Ceremony',
    '9:00 AM',
    'Main Auditorium',
    status: Status.attended,
  ),
  live,
  Event(
    'hack',
    'Hackathon Demo Round',
    '12:30 PM',
    'CS Block Lab 2',
    end: '1:00 PM',
  ),
  Event(
    'drone',
    'Drone Flight Demo',
    '2:00 PM',
    'Sports Ground',
    club: 'Drone Club',
    sessions: ['22 NOV', '29 NOV', '06 DEC', '13 DEC', '20 DEC', '27 DEC'],
    description:
        'Take the quad up solo for the first time. Bring goggles; batteries on us.',
    end: '3:30 PM',
  ),
  Event(
    'circuit',
    'Circuit Design Contest',
    '4:30 PM',
    'EC Block Hall 1',
    end: '6:00 PM',
  ),
  Event('walk', 'Photography Walk', '5:15 PM', 'Main Gate'),
  Event('mic', 'Open Mic Night', '6:00 PM', 'Student Activity Centre'),
  Event('quiz', 'Quiz Finals', '7:00 PM', 'Seminar Hall'),
  Event('movie', 'Movie Under Stars', '8:00 PM', 'Sports Ground'),
];
const historyItems = [
  (
    day: 'SAT 20 DEC',
    name: 'Project Showcase',
    time: '10:42 AM',
    venue: 'Main Ground',
  ),
  (
    day: 'SAT 20 DEC',
    name: 'Inauguration Ceremony',
    time: '9:00 AM',
    venue: 'Main Auditorium',
  ),
  (
    day: 'FRI 19 DEC',
    name: 'Intro to Rust · Session 3/8',
    time: '5:00 PM',
    venue: 'CS Block Lab 1',
  ),
  (
    day: 'THU 18 DEC',
    name: 'Alumni Guest Talk',
    time: '4:00 PM',
    venue: 'Seminar Hall',
  ),
  (
    day: 'WED 17 DEC',
    name: 'Drone Building · Session 4/6',
    time: '3:00 PM',
    venue: 'Sports Ground',
  ),
  (
    day: 'TUE 16 DEC',
    name: 'Circuit Basics Workshop',
    time: '2:00 PM',
    venue: 'EC Block Hall 1',
  ),
];
const students = [
  (name: 'Meera K.', points: 560),
  (name: 'Rohan T.', points: 545),
  (name: 'Ishita B.', points: 530),
  (name: 'Kabir S.', points: 515),
  (name: 'Ananya R.', points: 498),
  (name: 'Dev P.', points: 470),
  (name: 'Sana M.', points: 455),
  (name: 'Arjun N.', points: 430),
  (name: 'Neha G.', points: 412),
  (name: 'Yash L.', points: 401),
  (name: 'Tara V.', points: 390),
  (name: 'Aarav Sharma', points: 380),
];
const clubs = [
  'Robotics Club',
  'Programming Club',
  'Electronics Society',
  'Cultural Society',
  'Music Club',
  'Photography Club',
  'Design Club',
  'Coding Ninjas',
  'Literary Society',
  'Quiz Club',
];
const checkedIn = [
  (name: 'Aarav Sharma', roll: '22BCS045', time: '10:44 AM'),
  (name: 'Meera K.', roll: '22BEC012', time: '10:44 AM'),
  (name: 'Rohan T.', roll: '23BCS101', time: '10:43 AM'),
  (name: 'Ishita B.', roll: '22BME077', time: '10:43 AM'),
  (name: 'Kabir S.', roll: '23BEE020', time: '10:42 AM'),
  (name: 'Ananya R.', roll: '22BCS118', time: '10:41 AM'),
  (name: 'Dev P.', roll: '22BEC064', time: '10:40 AM'),
];
List<Attendance> olderHistory(int offset) {
  final month = const ['DEC', 'NOV', 'OCT', 'SEP'][offset];
  return [
    for (int j = 0; j < schedule.length; j++)
      (
        day: '${24 - j} $month',
        name: schedule[j].title,
        time: schedule[j].time,
        venue: schedule[j].venue,
      ),
  ];
}

const planned = [
  Event(
    'solder',
    'Soldering Night',
    '7:00 PM',
    'EC Lab 3',
    day: 'Mon 22 Dec',
    end: '9:00 PM',
  ),
  Event(
    'alumni',
    'Alumni Robotics Talk',
    '4:00 PM',
    'Seminar Hall',
    day: 'Wed 24 Dec',
    end: '5:30 PM',
    status: Status.draft,
  ),
];
const past = [
  Event(
    'opening',
    'Inauguration Ceremony',
    '9:00 AM',
    'Main Auditorium',
    status: Status.ended,
  ),
  Event(
    'intro',
    'Intro to Robotics · S4',
    '5:00 PM',
    'EC Lab',
    day: 'Fri 19 Dec',
    status: Status.ended,
  ),
  Event(
    'line',
    'Line Follower Lab',
    '3:00 PM',
    'EC Lab',
    day: 'Thu 18 Dec',
    status: Status.ended,
  ),
  Event(
    'sensor',
    'Sensor Basics',
    '2:00 PM',
    'EC Lab',
    day: 'Tue 16 Dec',
    status: Status.ended,
  ),
  Event(
    'meet',
    'Freshers Meetup',
    '6:00 PM',
    'Seminar Hall',
    day: 'Mon 15 Dec',
    status: Status.cancelled,
  ),
];
const headcounts = {
  'opening': 118,
  'intro': 54,
  'line': 41,
  'sensor': 47,
  'meet': 96,
};

/// Additional local rows for mock pagination and roll number search.
final guestList = <Attendee>[
  ...checkedIn,
  for (int i = checkedIn.length; i < 62; i++)
    (
      name: students[i % students.length].name,
      roll: "23BCS${(120 + i).toString().padLeft(3, '0')}",
      time: "10:${(40 - i ~/ 6).toString().padLeft(2, '0')} AM",
    ),
];
const nextStudents = [
  (name: 'Aditi S.', points: 375),
  (name: 'Aman D.', points: 365),
  (name: 'Kritika R.', points: 350),
  (name: 'Nitin A.', points: 340),
  (name: 'Gaurav M.', points: 325),
  (name: 'Riya S.', points: 320),
  (name: 'Anuj K.', points: 300),
  (name: 'Nisha C.', points: 290),
  (name: 'Shruti B.', points: 285),
  (name: 'Ishaan T.', points: 280),
  (name: 'Pooja M.', points: 272),
  (name: 'Harsh V.', points: 264),
  (name: 'Simran K.', points: 256),
  (name: 'Vikas R.', points: 248),
  (name: 'Tanvi J.', points: 240),
  (name: 'Mohit B.', points: 232),
  (name: 'Sneha P.', points: 224),
  (name: 'Rahul D.', points: 216),
  (name: 'Kavya N.', points: 208),
  (name: 'Aditya G.', points: 200),
  (name: 'Priya C.', points: 192),
  (name: 'Manav S.', points: 184),
  (name: 'Divya L.', points: 176),
  (name: 'Karan A.', points: 168),
  (name: 'Nikita H.', points: 160),
  (name: 'Sahil Y.', points: 152),
  (name: 'Anjali F.', points: 144),
  (name: 'Varun O.', points: 136),
  (name: 'Megha U.', points: 128),
  (name: 'Rohit E.', points: 120),
  (name: 'Swati I.', points: 112),
  (name: 'Deepak W.', points: 104),
  (name: 'Payal Z.', points: 96),
  (name: 'Akash Q.', points: 88),
  (name: 'Komal X.', points: 80),
  (name: 'Naveen B.', points: 72),
  (name: 'Ritika D.', points: 64),
  (name: 'Suraj P.', points: 56),
  (name: 'Bhavna K.', points: 48),
];
