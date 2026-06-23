import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SelectDataPage extends StatefulWidget {

  final bool isDoctor;

  const SelectDataPage({
    super.key,
    required this.isDoctor,
  });

  @override
  State<SelectDataPage> createState() =>
      _SelectDataPageState();
}

class _SelectDataPageState
    extends State<SelectDataPage> {

  String keyword = '';

  @override
  Widget build(BuildContext context) {

    return Container(

      height: MediaQuery.of(context).size.height * 0.85,

      padding: const EdgeInsets.all(16),

      child: Column(

        children: [

          Row(

            children: [

              Icon(

                widget.isDoctor
                    ? Icons.person_search
                    : Icons.local_hospital,

                color: Colors.green,
              ),

              const SizedBox(width: 10),

              Text(

                widget.isDoctor
                    ? "Chọn bác sĩ"
                    : "Chọn chuyên khoa",

                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              IconButton(

                onPressed: () {
                  Navigator.pop(context);
                },

                icon: const Icon(Icons.close),
              ),
            ],
          ),

          const SizedBox(height: 20),

          TextField(

            decoration: InputDecoration(

              hintText: widget.isDoctor
                  ? "Tìm bác sĩ..."
                  : "Tìm chuyên khoa...",

              prefixIcon: const Icon(
                Icons.search,
              ),

              border: OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(16),
              ),
            ),

            onChanged: (value) {

              setState(() {
                keyword = value.toLowerCase();
              });
            },
          ),

          const SizedBox(height: 20),

          Expanded(

            child: StreamBuilder<QuerySnapshot>(

              stream: FirebaseFirestore.instance
                  .collection(
                widget.isDoctor
                    ? 'dsbs'
                    : 'khoakham',
              )
                  .snapshots(),

              builder: (context, snapshot) {

                if (!snapshot.hasData) {

                  return const Center(
                    child:
                    CircularProgressIndicator(),
                  );
                }

                final docs = snapshot.data!.docs;

                final filteredDocs =
                docs.where((doc) {

                  if (widget.isDoctor) {

                    final ten =
                    doc['tenBacSi']
                        .toString()
                        .toLowerCase();

                    return ten.contains(keyword);
                  }

                  final tenKhoa =
                  doc['tenKhoa']
                      .toString()
                      .toLowerCase();

                  return tenKhoa.contains(keyword);

                }).toList();

                return ListView.separated(

                  itemCount:
                  filteredDocs.length,

                  separatorBuilder:
                      (_, __) =>
                  const Divider(),

                  itemBuilder:
                      (context, index) {

                    final data =
                    filteredDocs[index];

                    if(widget.isDoctor){

                      return ListTile(

                        leading:
                        const CircleAvatar(

                          backgroundColor:
                          Color(
                            0xffE8F5E9,
                          ),

                          child: Icon(
                            Icons.person,
                            color:
                            Colors.green,
                          ),
                        ),

                        title: Text(
                          data['tenBacSi'],
                          style:
                          const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        subtitle: Column(

                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            Text(
                              data['hocVi'],
                            ),

                            Text(

                              data['khoaKham'],

                              style:
                              const TextStyle(
                                color:
                                Colors.green,
                              ),
                            ),
                          ],
                        ),

                        trailing:
                        const Icon(
                          Icons.chevron_right,
                        ),

                        onTap: () {

                          Navigator.pop(
                            context,
                            data,
                          );
                        },
                      );
                    }

                    return ListTile(

                      leading:
                      const CircleAvatar(

                        backgroundColor:
                        Color(
                          0xffE8F5E9,
                        ),

                        child: Icon(

                          Icons.local_hospital,

                          color:
                          Colors.green,
                        ),
                      ),

                      title: Text(
                        data['tenKhoa'],
                      ),

                      trailing:
                      const Icon(
                        Icons.chevron_right,
                      ),

                      onTap: () {

                        Navigator.pop(
                          context,
                          data['tenKhoa'],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}